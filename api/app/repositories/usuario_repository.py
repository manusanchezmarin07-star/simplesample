from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.models.usuario import Usuario


def obtener_por_email(db: Session, email: str) -> Usuario | None:
    """Consulta parametrizada: SQLAlchemy nunca concatena el email en el SQL."""
    return db.scalar(select(Usuario).where(Usuario.email == email))


def crear(db: Session, nombre: str, email: str, password_hash: str) -> Usuario:
    """Inserta el usuario. Si la BD rechaza el INSERT, deshace y relanza el error."""
    usuario = Usuario(nombre=nombre, email=email, password_hash=password_hash)
    db.add(usuario)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise
    db.refresh(usuario)
    return usuario
