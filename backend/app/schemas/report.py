import datetime

from pydantic import BaseModel, ConfigDict, Field


class ReportCreate(BaseModel):
    profile_id: int | None = None
    title: str
    type: str = Field(pattern="^(Symptom|Image|Combined)$")
    # Optional links to the source records this report summarizes —
    # wired up for real PDF generation in Phase 11.
    symptom_assessment_id: int | None = None
    image_analysis_id: int | None = None


class ReportOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    type: str
    file_path: str | None
    created_at: datetime.datetime
