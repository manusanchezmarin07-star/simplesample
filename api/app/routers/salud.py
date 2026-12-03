from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.database import get_db

router = APIRouter(tags=["Estado"])


@router.get(
    "/salud",
    summary="Comprobar que la API y la base de datos responden",
    description="Ejecuta `SELECT 1` contra PostgreSQL. Devuelve 503 si la BD no responde.",
)
def salud(db: Annotated[Session, Depends(get_db)]):
    try:
        db.execute(text("SELECT 1"))
    except SQLAlchemyError:
        raise HTTPException(status.HTTP_503_SERVICE_UNAVAILABLE, "Base de datos no disponible.")
    return {"api": "ok", "base_de_datos": "ok"}
