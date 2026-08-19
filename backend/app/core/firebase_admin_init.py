import firebase_admin
from firebase_admin import credentials

from ..config import settings

_app: firebase_admin.App | None = None


def get_firebase_app() -> firebase_admin.App:
    """Lazily initializes the Firebase Admin SDK exactly once, using the
    service account JSON pointed to by FIREBASE_SERVICE_ACCOUNT_PATH.

    This is used ONLY to verify ID tokens issued by the Flutter app's
    Firebase Authentication (Phase 2) — no other Firebase service
    (Firestore, Storage, etc.) is touched from the backend.
    """
    global _app
    if _app is None:
        cred = credentials.Certificate(settings.firebase_service_account_path)
        _app = firebase_admin.initialize_app(cred)
    return _app
