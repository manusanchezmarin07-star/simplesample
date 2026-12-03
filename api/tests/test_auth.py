import jwt

from app.config import settings


def test_registro_correcto(client, datos_registro):
    respuesta = client.post("/auth/registro", json=datos_registro)

    assert respuesta.status_code == 201
    cuerpo = respuesta.json()
    assert cuerpo["email"] == datos_registro["email"]
    assert cuerpo["nombre"] == datos_registro["nombre"]
    assert "id" in cuerpo and "created_at" in cuerpo
    # Nunca se devuelve ni la contraseña ni su hash.
    assert "password" not in cuerpo
    assert "password_hash" not in cuerpo


def test_registro_email_repetido_devuelve_409(client, datos_registro):
    assert client.post("/auth/registro", json=datos_registro).status_code == 201

    respuesta = client.post("/auth/registro", json=datos_registro)

    assert respuesta.status_code == 409
    assert respuesta.json()["detail"] == "Ese email ya está registrado."


def test_registro_unique_de_la_bd_como_ultima_red_devuelve_409(
    client, datos_registro, monkeypatch
):
    """Simula una carrera: la comprobación previa no ve al usuario, pero la BD sí lo rechaza."""
    assert client.post("/auth/registro", json=datos_registro).status_code == 201
    monkeypatch.setattr(
        "app.repositories.usuario_repository.obtener_por_email", lambda db, email: None
    )

    respuesta = client.post("/auth/registro", json=datos_registro)

    assert respuesta.status_code == 409


def test_salud_comprueba_la_base_de_datos(client):
    respuesta = client.get("/salud")

    assert respuesta.status_code == 200
    assert respuesta.json() == {"api": "ok", "base_de_datos": "ok"}


def test_registro_email_con_formato_invalido_devuelve_422(client, datos_registro):
    datos_registro["email"] = "esto-no-es-un-email"

    respuesta = client.post("/auth/registro", json=datos_registro)

    assert respuesta.status_code == 422


def test_login_correcto_devuelve_jwt(client, datos_registro):
    registro = client.post("/auth/registro", json=datos_registro)
    assert registro.status_code == 201

    respuesta = client.post(
        "/auth/login",
        json={"email": datos_registro["email"], "password": datos_registro["password"]},
    )

    assert respuesta.status_code == 200
    cuerpo = respuesta.json()
    assert cuerpo["token_type"] == "bearer"
    payload = jwt.decode(
        cuerpo["access_token"], settings.jwt_secret_key, algorithms=[settings.jwt_algorithm]
    )
    # El sub es el id del usuario recién creado.
    assert payload["sub"] == registro.json()["id"]
    assert "exp" in payload


def test_email_se_normaliza_a_minusculas(client, datos_registro):
    """Registrar con mayúsculas y entrar con otra capitalización es la misma cuenta."""
    datos_registro["email"] = datos_registro["email"].upper()
    assert client.post("/auth/registro", json=datos_registro).status_code == 201

    respuesta = client.post(
        "/auth/login",
        json={"email": datos_registro["email"].lower(), "password": datos_registro["password"]},
    )

    assert respuesta.status_code == 200


def test_login_incorrecto_devuelve_401_con_el_mismo_mensaje(client, datos_registro):
    assert client.post("/auth/registro", json=datos_registro).status_code == 201

    contrasena_mala = client.post(
        "/auth/login", json={"email": datos_registro["email"], "password": "otra-contrasena"}
    )
    email_inexistente = client.post(
        "/auth/login",
        json={"email": "pytest-no-existe@correo-prueba.com", "password": datos_registro["password"]},
    )

    assert contrasena_mala.status_code == 401
    assert email_inexistente.status_code == 401
    # Mismo mensaje: no se revela qué falló.
    assert contrasena_mala.json() == email_inexistente.json()
