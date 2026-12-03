"""Hash de contraseñas y tokens JWT.

Librerías según el tutorial oficial de FastAPI (OAuth2 con JWT), ver D-16:
https://fastapi.tiangolo.com/tutorial/security/oauth2-jwt/
"""

from datetime import UTC, datetime, timedelta

import jwt
from pwdlib import PasswordHash

from app.config import settings

password_hash = PasswordHash.recommended()  # Argon2

# Hash de relleno: se usa cuando el email no existe, para que el login tarde
# lo mismo exista o no el usuario (evita enumerar emails midiendo tiempos).
DUMMY_HASH = password_hash.hash("contrasena-de-relleno")


def hash_password(password: str) -> str:
    return password_hash.hash(password)


def verify_password(password: str, hashed: str) -> bool:
    return password_hash.verify(password, hashed)


def create_access_token(subject: str) -> str:
    """JWT firmado con `sub` (id del usuario) y `exp` (caducidad)."""
    expire = datetime.now(UTC) + timedelta(minutes=settings.jwt_expire_minutes)
    payload = {"sub": subject, "exp": expire}
    return jwt.encode(payload, settings.jwt_secret_key, algorithm=settings.jwt_algorithm)
