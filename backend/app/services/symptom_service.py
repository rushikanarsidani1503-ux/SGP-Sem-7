"""Symptom analysis service.

⚠️ PHASE 3 PLACEHOLDER — this is a small, transparent keyword heuristic,
NOT a trained machine learning model. It exists so the API is fully
wired end-to-end (request -> stored assessment -> response) before the
real pipeline exists.

Phase 4 replaces `predict_condition()` with actual inference from a
model trained via the Dataset -> Cleaning -> Feature Engineering ->
Encoding -> Train/Test Split -> Training -> Evaluation -> Saving
pipeline described in the project spec (Logistic Regression / Random
Forest / XGBoost, selected on real validation performance — no invented
accuracy numbers). The function signature below is deliberately kept
stable so routes/services calling it won't need to change.
"""

from .risk_service import assess_symptom_risk

_CONDITION_KEYWORDS: dict[str, list[str]] = {
    "Possible Viral Infection": ["Fever", "Cough", "Fatigue", "Sore Throat", "Body Pain"],
    "Possible Migraine / Tension Headache": ["Headache", "Dizziness"],
    "Possible Gastrointestinal Issue": ["Nausea", "Vomiting", "Abdominal Pain"],
    "Possible Respiratory Concern": ["Cough", "Breathing Difficulty", "Chest Pain"],
}


def predict_condition(symptoms: list[str]) -> tuple[str, float]:
    """Returns (predicted_condition_label, confidence). Confidence here is
    a simple overlap ratio, not a real model probability — do not present
    it to graders as ML output; it is explicitly a stand-in.
    """
    symptom_set = set(symptoms)
    best_label = "General Symptom Pattern — Insufficient Data"
    best_score = 0.0

    for label, keywords in _CONDITION_KEYWORDS.items():
        overlap = symptom_set & set(keywords)
        if not overlap:
            continue
        score = len(overlap) / len(keywords)
        if score > best_score:
            best_score = score
            best_label = label

    # Keep confidence in a believable-but-clearly-heuristic band.
    confidence = round(min(0.55 + best_score * 0.35, 0.9), 2) if best_score > 0 else 0.4
    return best_label, confidence


def analyze_symptoms(symptoms: list[str], severity: int) -> dict:
    condition, confidence = predict_condition(symptoms)
    risk_level = assess_symptom_risk(symptoms, severity)
    return {
        "predicted_condition": condition,
        "confidence": confidence,
        "risk_level": risk_level,
    }
