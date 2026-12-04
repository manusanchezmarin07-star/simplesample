from fastapi import FastAPI

from app.routers import auth, salud

app = FastAPI(
    title="SimpleSample API",
    version="0.1.0",
    description=(
        "API mínima del Sprint 2: registro e inicio de sesión de usuarios. "
        "Arquitectura por capas: routers → servicios → repositorios → BD (D-08)."
    ),
)

app.include_router(auth.router)
app.include_router(salud.router)
