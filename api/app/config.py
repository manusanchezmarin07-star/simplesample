from pathlib import Path
from typing import Literal

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

# El .env vive en api/, no en la carpeta desde la que se lance uvicorn.
ENV_FILE = Path(__file__).resolve().parent.parent / ".env"


class Settings(BaseSettings):
    """Configuración leída de variables de entorno o del fichero .env."""

    model_config = SettingsConfigDict(env_file=ENV_FILE, env_file_encoding="utf-8")

    database_url: str
    jwt_secret_key: str
    jwt_algorithm: Literal["HS256"] = "HS256"
    jwt_expire_minutes: int = 30

    @field_validator("jwt_secret_key")
    @classmethod
    def clave_jwt_segura(cls, valor: str) -> str:
        """Rechaza el marcador de .env.example y las claves cortas: la API no arranca con una clave pública."""
        if valor == "CAMBIA_ESTA_CLAVE" or len(valor) < 32:
            raise ValueError(
                "JWT_SECRET_KEY no es segura: genera una de 64 caracteres con "
                "python -c \"import secrets; print(secrets.token_hex(32))\""
            )
        return valor


settings = Settings()
