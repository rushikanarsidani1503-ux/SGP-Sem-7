from fastapi import Depends, Header, HTTPException, status
from firebase_admin import auth as firebase_auth
from sqlalchemy.orm import Session

from ..database.database import get_db
from ..database.models import Profile, User
from .firebase_admin_init import get_firebase_app


def _extract_bearer_token(authorization: str | None) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing or malformed Authorization header. Expected 'Bearer <Firebase ID token>'.",
        )
    return authorization.removeprefix("Bearer ").strip()


def get_decoded_token(authorization: str | None = Header(default=None)) -> dict:
    """Verifies the Firebase ID token sent by the Flutter app and returns
    its decoded claims (uid, email, email_verified, name, ...).

    Every protected route depends on this (directly or via get_current_user)
    — never trust a client-supplied user id without this check.
    """
    token = _extract_bearer_token(authorization)
    get_firebase_app()  # ensure initialized
    try:
        return firebase_auth.verify_id_token(token)
    except Exception as exc:  # firebase_admin raises several distinct error types
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Invalid or expired authentication token: {exc}",
        ) from exc


def get_current_user(
    decoded: dict = Depends(get_decoded_token),
    db: Session = Depends(get_db),
) -> User:
    """Resolves (and lazily creates/updates) the local `User` row that
    mirrors the Firebase-authenticated caller. Almost every route should
    depend on this rather than get_decoded_token directly."""
    uid = decoded.get("uid")
    email = decoded.get("email", "")
    name = decoded.get("name")
    email_verified = bool(decoded.get("email_verified", False))

    user = db.query(User).filter(User.firebase_uid == uid).first()
    if user is None:
        user = User(firebase_uid=uid, email=email, name=name, email_verified=email_verified)
        db.add(user)
        db.commit()
        db.refresh(user)

        # Every new user gets a default "Self" profile so symptom
        # assessments, appointments, etc. always have somewhere to attach.
        default_profile = Profile(user_id=user.id, name=name or "Self", relation="Self")
        db.add(default_profile)
        db.commit()
    else:
        changed = False
        if user.email != email:
            user.email = email
            changed = True
        if name and user.name != name:
            user.name = name
            changed = True
        if user.email_verified != email_verified:
            user.email_verified = email_verified
            changed = True
        if changed:
            db.commit()
            db.refresh(user)

    return user


def get_default_profile(db: Session, user: User) -> Profile:
    profile = db.query(Profile).filter(Profile.user_id == user.id, Profile.relation == "Self").first()
    if profile is None:
        # Should only happen for accounts created before this logic
        # existed — self-heal instead of erroring.
        profile = Profile(user_id=user.id, name=user.name or "Self", relation="Self")
        db.add(profile)
        db.commit()
        db.refresh(profile)
    return profile


def resolve_profile(db: Session, user: User, profile_id: int | None) -> Profile:
    """Returns the requested profile if it belongs to the caller, else the
    caller's default 'Self' profile. Used by every route that accepts an
    optional profile_id (Family Profiles support)."""
    if profile_id is None:
        return get_default_profile(db, user)

    profile = db.query(Profile).filter(Profile.id == profile_id, Profile.user_id == user.id).first()
    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profile not found or does not belong to the authenticated user.",
        )
    return profile
