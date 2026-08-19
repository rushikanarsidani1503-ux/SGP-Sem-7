import os
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Central app configuration, loaded from environment variables / .env.
    Never hardcode paths or secrets elsewhere — import `settings` instead.
    """

    model_config = SettingsConfigDict(
        env_file=".env", env_file_encoding="utf-8", extra="ignore", protected_namespaces=("settings_",)
    )

    database_url: str = "sqlite:///./medvision.db"

    firebase_service_account_path: str = "./serviceAccountKey.json"

    cors_origins: str = "*"

    upload_dir: str = "./uploads"
    heatmap_dir: str = "./heatmaps"
    report_dir: str = "./reports"
    model_dir: str = "./models"

    @property
    def cors_origin_list(self) -> list[str]:
        if self.cors_origins.strip() == "*":
            return ["*"]
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


settings = Settings()

# Make sure local storage directories exist at import time.
for _dir in [settings.upload_dir, settings.heatmap_dir, settings.report_dir, settings.model_dir]:
    os.makedirs(_dir, exist_ok=True)
