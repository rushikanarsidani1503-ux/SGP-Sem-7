"""Rule-based risk/urgency engine.

Per the project spec, emergency status must NEVER be derived only from an
ML probability — explicit red-flag symptom rules always take priority.
This is a minimal version; Phase 9 formalizes and expands it into its own
dedicated engine with a fuller rule set and clearer test coverage.
"""

RED_FLAG_SYMPTOMS = {
    "Breathing Difficulty",
    "Chest Pain",
}

HIGH_RISK_SYMPTOMS = {
    "Vomiting",
    "Abdominal Pain",
}


def assess_symptom_risk(symptoms: list[str], severity: int) -> str:
    """Returns one of LOW / MODERATE / HIGH / EMERGENCY.

    Rules (checked in order — first match wins):
    1. Any red-flag symptom + severity >= 7  -> EMERGENCY
    2. Any red-flag symptom (any severity)   -> HIGH
    3. Any high-risk symptom + severity >= 8 -> HIGH
    4. severity >= 8                          -> MODERATE
    5. severity >= 5                          -> MODERATE
    6. otherwise                               -> LOW
    """
    symptom_set = set(symptoms)

    if symptom_set & RED_FLAG_SYMPTOMS:
        return "EMERGENCY" if severity >= 7 else "HIGH"

    if symptom_set & HIGH_RISK_SYMPTOMS and severity >= 8:
        return "HIGH"

    if severity >= 8:
        return "MODERATE"
    if severity >= 5:
        return "MODERATE"

    return "LOW"


def assess_image_risk(prediction: str, confidence: float) -> str:
    """Placeholder image risk mapping until the real image model + this
    engine are properly integrated in Phase 5/6/9. Deliberately
    conservative: never returns EMERGENCY from image confidence alone.
    """
    prediction_lower = prediction.lower()
    if "pneumonia" in prediction_lower and confidence >= 0.75:
        return "HIGH"
    if "pneumonia" in prediction_lower:
        return "MODERATE"
    return "LOW"
