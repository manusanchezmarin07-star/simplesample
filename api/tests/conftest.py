import pytest
from fastapi.testclient import TestClient
from sqlalchemy import text

from app.database import engine
from app.main import app

# Todos los emails de prueba empiezan así; es lo único que se borra al terminar.
PREFIJO = "pytest-"
DOMINIO = "@correo-prueba.com"


def _borrar_usuarios_de_prueba() -> None:
    with engine.begin() as conexion:
        conexion.execute(
            text("DELETE FROM usuario WHERE email LIKE :patron"),
            {"patron": f"{PREFIJO}%{DOMINIO}"},
        )


@pytest.fixture(autouse=True)
def limpiar_bd():
    """Antes y después de cada test: la BD no se queda con basura."""
    _borrar_usuarios_de_prueba()
    yield
    _borrar_usuarios_de_prueba()


@pytest.fixture
def client() -> TestClient:
    return TestClient(app)


@pytest.fixture
def datos_registro() -> dict:
    return {
        "nombre": "Usuario de prueba",
        "email": f"{PREFIJO}uno{DOMINIO}",
        "password": "contrasena-de-prueba",
    }
