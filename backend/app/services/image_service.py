"""Image analysis service.

⚠️ PHASE 3 STUB. This does NOT run any real model — it validates and
stores the uploaded file so the endpoint, database, and Flutter client
are fully wired end-to-end. Phase 5 replaces `analyze_image()` with real
transfer-learning inference (DenseNet/ResNet/EfficientNet, Normal vs
Pneumonia on a legitimate chest X-ray dataset), and Phase 6 adds Grad-CAM
heatmap generation into `heatmap_path`. Keep this function's signature
stable so the route doesn't need to change when that lands.
"""

import os
import uuid

from fastapi import UploadFile

from ..config import settings
from .risk_service import assess_image_risk

ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
MAX_FILE_SIZE_BYTES = 8 * 1024 * 1024  # 8 MB


def validate_image(file: UploadFile, contents: bytes) -> None:
    if file.content_type not in ALLOWED_CONTENT_TYPES:
        raise ValueError(f"Unsupported file type: {file.content_type}. Allowed: {', '.join(ALLOWED_CONTENT_TYPES)}")
    if len(contents) > MAX_FILE_SIZE_BYTES:
        raise ValueError(f"File too large ({len(contents)} bytes). Max allowed is {MAX_FILE_SIZE_BYTES} bytes.")
    if len(contents) == 0:
        raise ValueError("Uploaded file is empty.")


def save_image(file: UploadFile, contents: bytes) -> str:
    """Saves the uploaded image to UPLOAD_DIR with a random filename and
    returns the relative path stored in the database."""
    ext = os.path.splitext(file.filename or "")[1].lower() or ".jpg"
    filename = f"{uuid.uuid4().hex}{ext}"
    path = os.path.join(settings.upload_dir, filename)
    with open(path, "wb") as f:
        f.write(contents)
    return path


def analyze_image(image_path: str) -> dict:
    """PLACEHOLDER prediction — not a real model. Always returns a fixed,
    clearly-labeled result so the Flutter result screen has something
    real to render while Phase 5/6 are built.
    """
    prediction = "Analysis Pending — Model Not Yet Trained (Phase 5)"
    confidence = 0.0
    risk_level = assess_image_risk(prediction, confidence)
    return {
        "prediction": prediction,
        "confidence": confidence,
        "risk_level": risk_level,
        "heatmap_path": None,  # populated starting Phase 6
    }
