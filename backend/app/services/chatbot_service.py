"""Chatbot service.

⚠️ PHASE 3 PLACEHOLDER — simple keyword-triggered canned responses, not a
real intent-detection + medical-knowledge-base pipeline. Phase 8 replaces
`generate_reply()` with the full architecture described in the spec
(Intent detection -> Medical knowledge base -> Safety rules -> Response),
built so an LLM can be swapped in later without changing callers.

Safety rules that MUST hold even in this placeholder (and every future
version): never claim certainty, never give a definitive diagnosis, never
pretend to be a doctor, never discourage seeking medical care, never give
unsafe emergency instructions.
"""

_SAFE_FALLBACK = (
    "Thanks for sharing that. I can't provide a diagnosis, but I can help you understand "
    "general health information and next steps. If your symptoms are severe or getting "
    "worse, please consult a healthcare professional or use the Emergency option."
)

_KEYWORD_RESPONSES: list[tuple[list[str], str]] = [
    (
        ["emergency", "chest pain", "can't breathe", "cannot breathe", "breathing difficulty"],
        "This sounds like it could be serious. Please use the CALL 108 option immediately or seek "
        "emergency medical care — I'm not able to assess emergencies safely over chat.",
    ),
    (
        ["grad-cam", "gradcam", "heatmap"],
        "The Grad-CAM heatmap highlights the regions of your image that most influenced the AI "
        "model's prediction. It's an explainability tool, not proof that a condition is present — "
        "a qualified professional should confirm any finding.",
    ),
    (
        ["report", "pdf"],
        "You can generate a PDF summary of any symptom or image analysis from its result screen, "
        "or from the Reports tab. It's meant to help you share findings with a doctor, not replace one.",
    ),
    (
        ["confidence", "accurate", "sure"],
        "AI confidence scores reflect how strongly the model's patterns match your input — they're "
        "not a guarantee of correctness. Please treat any result as a screening aid, not a diagnosis.",
    ),
]


def generate_reply(message: str) -> str:
    lowered = message.lower()
    for keywords, response in _KEYWORD_RESPONSES:
        if any(k in lowered for k in keywords):
            return response
    return _SAFE_FALLBACK
