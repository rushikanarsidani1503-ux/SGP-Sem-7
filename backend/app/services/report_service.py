"""Report generation service.

⚠️ PHASE 3 STUB. `create_report_record()` writes a Report row so the
Reports list/history endpoints are fully wired end-to-end, but does NOT
generate an actual PDF file — file_path stays null until Phase 11 adds
real PDF generation (patient info, symptoms, AI results, Grad-CAM,
disclaimer, etc., per the project spec) and starts writing into
REPORT_DIR.
"""


def build_report_title(report_type: str) -> str:
    if report_type == "Symptom":
        return "Symptom Assessment Report"
    if report_type == "Image":
        return "Chest X-Ray Analysis Report"
    return "Combined Health Report"
