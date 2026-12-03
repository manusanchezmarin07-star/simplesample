from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

# El .env vive en api/, no en la carpeta desde la que se lance uvicorn.
ENV_FILE = Path(__file__).resolve().parent.parent / ".env"


class Settings(BaseSettings):
    """Configuración leída de variables de entorno o del fichero .env."""

    model_config = SettingsConfigDict(env_file=ENV_FILE, env_file_encoding="utf-8")

    database_url: str
    jwt_secret_key: str
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 30


settings = Settings()
