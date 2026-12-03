# API de SimpleSample

API mínima con FastAPI (Sprint 2, issue #21): registro e inicio de sesión de usuarios, más un endpoint de salud. Arquitectura por capas (D-08). Explicación detallada en `docs/sprint2/api-explicada.md`.

## Requisitos

- Python 3.11 o superior (se ha probado con 3.13).
- PostgreSQL 16 con la base de datos `simplesample` creada y el rol `simplesample_api` (ver `bd/README.md`).

## Instalación (Windows, PowerShell)

Desde la carpeta `api/`:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Edita `.env` y rellena:

- `DATABASE_URL`: pon la contraseña de `simplesample_api` (nunca la de `postgres`).
- `JWT_SECRET_KEY`: genera una con `python -c "import secrets; print(secrets.token_hex(32))"`.

`.env` está en el `.gitignore`: no se sube a Git.

## Arrancar

```powershell
python -m uvicorn app.main:app --reload
```

- Swagger: http://127.0.0.1:8000/docs
- Salud: http://127.0.0.1:8000/salud

## Endpoints

| Método | Ruta | Qué hace | Respuestas |
|---|---|---|---|
| POST | `/auth/registro` | Crea un usuario | 201, 409 (email repetido), 422 (datos inválidos) |
| POST | `/auth/login` | Devuelve un JWT (caduca a los 30 min) | 200, 401 (credenciales incorrectas) |
| GET | `/salud` | Comprueba la conexión a la BD | 200, 503 |

## Pruebas

```powershell
python -m pytest
```

Las pruebas usan la base de datos real y borran los usuarios que crean (emails que empiezan por `pytest-`).
