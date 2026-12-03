import uuid
from datetime import datetime

from pydantic import BaseModel, ConfigDict, EmailStr, Field


class RegistroIn(BaseModel):
    nombre: str = Field(
        min_length=1, max_length=50, description="Nombre visible del usuario.",
        examples=["Manu"],
    )
    email: EmailStr = Field(
        max_length=254, description="Correo electrónico. Debe ser único.",
        examples=["manu@correo.com"],
    )
    password: str = Field(
        min_length=8, max_length=128,
        description="Contraseña en claro (mínimo 8 caracteres). Nunca se guarda: solo su hash.",
        examples=["una-contrasena-larga"],
    )


class LoginIn(BaseModel):
    email: EmailStr = Field(description="Correo con el que te registraste.", examples=["manu@correo.com"])
    password: str = Field(max_length=128, description="Tu contraseña.", examples=["una-contrasena-larga"])


class UsuarioOut(BaseModel):
    """Usuario tal y como lo devuelve la API: nunca incluye password_hash."""

    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID = Field(description="Identificador único (UUID).")
    nombre: str = Field(examples=["Manu"])
    email: EmailStr = Field(examples=["manu@correo.com"])
    es_publico: bool = Field(description="Si el perfil es público (por defecto, sí).")
    created_at: datetime = Field(description="Fecha de registro.")


class TokenOut(BaseModel):
    access_token: str = Field(description="JWT firmado. Caduca a los 30 minutos.")
    token_type: str = Field(default="bearer", examples=["bearer"])


class ErrorOut(BaseModel):
    # Sin ejemplo fijo: cada endpoint declara el suyo en `responses` (409 y 401 dicen cosas distintas).
    detail: str = Field(description="Mensaje de error.")
