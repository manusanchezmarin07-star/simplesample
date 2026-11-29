# Endpoints de la API REST — SimpleSample

API construida con Python + FastAPI, desplegada en Railway. Base para el contrato OpenAPI del CE.h (Sprint 2).

> Estado: borrador inicial. Se irá refinando durante la implementación (Sprint 3).

## Autenticación

| Método | Endpoint | Descripción |
|---|---|---|
| POST | /auth/registro | Crear cuenta nueva |
| POST | /auth/login | Obtener token JWT |
| POST | /auth/logout | Invalidar token |

## Samples

| Método | Endpoint | Descripción |
|---|---|---|
| GET | /samples | Biblioteca personal del usuario autenticado |
| POST | /samples | Subir un sample nuevo |
| DELETE | /samples/:id | Borrar un sample |
| GET | /samples/top | Samples más estrellados (buscador dentro de proyectos) |

## Proyectos

| Método | Endpoint | Descripción |
|---|---|---|
| GET | /proyectos | Lista de proyectos del usuario autenticado |
| GET | /proyectos/:id | Cargar un proyecto completo (pistas + pasos del secuenciador) |
| POST | /proyectos | Crear proyecto nuevo |
| PUT | /proyectos/:id | Guardar cambios en un proyecto existente |
| DELETE | /proyectos/:id | Borrar proyecto |

## Foro

| Método | Endpoint | Descripción |
|---|---|---|
| GET | /publicaciones?page=1&limit=20 | Feed del inicio (todos los usuarios, paginado) |
| GET | /publicaciones/mias | Publicaciones del usuario autenticado |
| POST | /publicaciones | Crear publicación |
| DELETE | /publicaciones/:id | Borrar publicación |
| POST | /publicaciones/:id/comentarios | Añadir comentario |
| POST | /publicaciones/:id/like | Dar like |
| DELETE | /publicaciones/:id/like | Quitar like |
| POST | /publicaciones/:id/estrella | Dar estrella |
| DELETE | /publicaciones/:id/estrella | Quitar estrella |

## Notas de diseño

- Todos los endpoints protegidos requieren token JWT en la cabecera `Authorization: Bearer <token>`.
- La paginación (`page` + `limit`) aplica al feed del inicio porque puede contener publicaciones de todos los usuarios. Las publicaciones propias no se paginan en esta versión.
- `GET /proyectos/:id` devuelve el proyecto completo incluyendo sus pistas y los pasos del secuenciador de cada pista, en una sola llamada, para no hacer múltiples peticiones al abrir un proyecto.
- FastAPI genera la documentación OpenAPI (Swagger UI) automáticamente en `/docs`.
