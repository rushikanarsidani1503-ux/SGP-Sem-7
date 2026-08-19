from fastapi import APIRouter, Depends, File, HTTPException, UploadFile, status
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session

from ..core.security import get_current_user, resolve_profile
from ..database.database import get_db
from ..database.models import ImageAnalysis, User
from ..schemas.image import ImageAnalyzeResponse, ImageHistoryItem
from ..services.image_service import analyze_image, save_image, validate_image

router = APIRouter(prefix="/api/images", tags=["Images"])


@router.post("/analyze", response_model=ImageAnalyzeResponse)
async def analyze(
    file: UploadFile = File(...),
    profile_id: int | None = None,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    profile = resolve_profile(db, user, profile_id)

    contents = await file.read()
    try:
        validate_image(file, contents)
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc)) from exc

    image_path = save_image(file, contents)
    result = analyze_image(image_path)

    record = ImageAnalysis(
        profile_id=profile.id,
        image_path=image_path,
        heatmap_path=result["heatmap_path"],
        prediction=result["prediction"],
        confidence=result["confidence"],
        risk_level=result["risk_level"],
    )
    db.add(record)
    db.commit()
    db.refresh(record)

    return ImageAnalyzeResponse(
        id=record.id,
        prediction=record.prediction,
        confidence=record.confidence,
        risk_level=record.risk_level,
        image_url=f"/api/images/file/{record.id}",
        heatmap_url=None,
    )


@router.get("/history", response_model=list[ImageHistoryItem])
def history(
    profile_id: int | None = None,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    profile = resolve_profile(db, user, profile_id)
    return (
        db.query(ImageAnalysis)
        .filter(ImageAnalysis.profile_id == profile.id)
        .order_by(ImageAnalysis.created_at.desc())
        .all()
    )


@router.get("/file/{analysis_id}")
def get_image_file(
    analysis_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Serves the originally uploaded image for a given analysis. Access
    is scoped to profiles owned by the authenticated user — this is not a
    public file server."""
    record = (
        db.query(ImageAnalysis)
        .join(ImageAnalysis.profile)
        .filter(ImageAnalysis.id == analysis_id, ImageAnalysis.profile.has(user_id=user.id))
        .first()
    )
    if record is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Image not found.")
    return FileResponse(record.image_path)
