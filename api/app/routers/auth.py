from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas.auth import ErrorOut, LoginIn, RegistroIn, TokenOut, UsuarioOut
from app.services import auth_service

router = APIRouter(prefix="/auth", tags=["Autenticación"])

DbDep = Annotated[Session, Depends(get_db)]


@router.post(
    "/registro",
    response_model=UsuarioOut,
    status_code=status.HTTP_201_CREATED,
    summary="Registrar un usuario nuevo",
    description="Crea la cuenta. La contraseña se guarda solo como hash (Argon2).",
    responses={
        409: {
            "model": ErrorOut,
            "description": "El email ya está registrado.",
            "content": {"application/json": {"example": {"detail": "Ese email ya está registrado."}}},
        }
    },
)
def registro(datos: RegistroIn, db: DbDep):
    try:
        return auth_service.registrar(db, datos)
    except auth_service.EmailYaRegistrado:
        raise HTTPException(status.HTTP_409_CONFLICT, "Ese email ya está registrado.")


@router.post(
    "/login",
    response_model=TokenOut,
    summary="Iniciar sesión",
    description="Comprueba las credenciales y devuelve un token JWT que caduca a los 30 minutos.",
    responses={
        401: {
            "model": ErrorOut,
            "description": "Credenciales incorrectas.",
            "content": {"application/json": {"example": {"detail": "Email o contraseña incorrectos."}}},
        }
    },
)
def login(datos: LoginIn, db: DbDep):
    try:
        token = auth_service.login(db, datos)
    except auth_service.CredencialesInvalidas:
        # Mismo mensaje falle el email o la contraseña.
        raise HTTPException(
            status.HTTP_401_UNAUTHORIZED,
            "Email o contraseña incorrectos.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return TokenOut(access_token=token)
