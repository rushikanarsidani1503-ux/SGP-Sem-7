from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

from ..config import settings

# check_same_thread=False is required for SQLite when used with FastAPI's
# threaded request handling. This is safe here because each request gets
# its own Session via the get_db dependency below.
connect_args = {"check_same_thread": False} if settings.database_url.startswith("sqlite") else {}

engine = create_engine(settings.database_url, connect_args=connect_args)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()


def get_db():
    """FastAPI dependency that yields a DB session and always closes it."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def init_db():
    """Creates all tables that don't exist yet. Called once on startup.
    For a college project this stands in for real migrations (Alembic
    would be the production choice)."""
    # Import models here so they're registered on Base.metadata before
    # create_all runs, without causing a circular import at module load.
    from . import models  # noqa: F401

    Base.metadata.create_all(bind=engine)
