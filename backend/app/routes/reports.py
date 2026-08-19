from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..core.security import get_current_user, resolve_profile
from ..database.database import get_db
from ..database.models import Report, User
from ..schemas.report import ReportCreate, ReportOut
from ..services.report_service import build_report_title

router = APIRouter(prefix="/api/reports", tags=["Reports"])


@router.post("", response_model=ReportOut, status_code=201)
def create_report(
    payload: ReportCreate,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    profile = resolve_profile(db, user, payload.profile_id)
    report = Report(
        profile_id=profile.id,
        title=payload.title or build_report_title(payload.type),
        type=payload.type,
        file_path=None,  # real PDF generation lands in Phase 11
    )
    db.add(report)
    db.commit()
    db.refresh(report)
    return report


@router.get("", response_model=list[ReportOut])
def list_reports(
    profile_id: int | None = None,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    profile = resolve_profile(db, user, profile_id)
    return db.query(Report).filter(Report.profile_id == profile.id).order_by(Report.created_at.desc()).all()
