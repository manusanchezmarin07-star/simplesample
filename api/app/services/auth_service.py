from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app import security
from app.models.usuario import Usuario
from app.repositories import usuario_repository
from app.schemas.auth import LoginIn, RegistroIn

# Código SQLSTATE de PostgreSQL para "violación de UNIQUE".
UNIQUE_VIOLATION = "23505"


class EmailYaRegistrado(Exception):
    """El email ya existe."""


class CredencialesInvalidas(Exception):
    """Email o contraseña incorrectos (no se distingue cuál, a propósito)."""


def _normalizar_email(email: str) -> str:
    return email.strip().lower()


def registrar(db: Session, datos: RegistroIn) -> Usuario:
    email = _normalizar_email(datos.email)

    # 1ª defensa: comprobación previa, para dar un 409 claro en el caso normal.
    if usuario_repository.obtener_por_email(db, email) is not None:
        raise EmailYaRegistrado

    try:
        return usuario_repository.crear(
            db, datos.nombre, email, security.hash_password(datos.password)
        )
    except IntegrityError as error:
        # 2ª defensa (última red): dos registros simultáneos pasan la comprobación
        # anterior, pero el UNIQUE de la BD solo deja entrar a uno.
        if getattr(error.orig, "sqlstate", None) == UNIQUE_VIOLATION:
            raise EmailYaRegistrado from error
        raise


def login(db: Session, datos: LoginIn) -> str:
    usuario = usuario_repository.obtener_por_email(db, _normalizar_email(datos.email))
    if usuario is None:
        # Se verifica contra un hash de relleno para que tarde lo mismo.
        security.verify_password(datos.password, security.DUMMY_HASH)
        raise CredencialesInvalidas
    if not security.verify_password(datos.password, usuario.password_hash):
        raise CredencialesInvalidas
    return security.create_access_token(str(usuario.id))
