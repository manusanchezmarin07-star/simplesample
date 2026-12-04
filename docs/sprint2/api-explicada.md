# API mínima explicada (issue #21)

Documento para defender la API ante el tribunal. Decisiones relacionadas: D-08 (arquitectura por capas), D-12 (seguridad de la BD) y D-16 (librerías de seguridad).

## 1. Qué hace la API

Tres endpoints: `POST /auth/registro` (crea un usuario), `POST /auth/login` (devuelve un token JWT) y `GET /salud` (comprueba que la BD responde). Swagger está en `/docs`.

## 2. Las capas

La petición baja por capas y la respuesta sube. Cada capa solo habla con la de debajo.

```
Cliente → routers → services → repositories → PostgreSQL
```

| Capa | Fichero | Responsabilidad |
|---|---|---|
| Entrada | `routers/auth.py`, `routers/salud.py` | Recibe HTTP, valida con los schemas y traduce los errores del servicio a códigos HTTP (409, 401). No tiene lógica de negocio. |
| Lógica | `services/auth_service.py` | Las reglas: ¿existe ya el email? ¿coincide la contraseña? Lanza excepciones propias, no sabe nada de HTTP. |
| Acceso a datos | `repositories/usuario_repository.py` | Las consultas SQL (con SQLAlchemy). Es la única capa que habla con la BD. |
| Modelo | `models/usuario.py` | Clase Python que representa la tabla `usuario`. |
| Contratos | `schemas/auth.py` | Qué datos entran y salen. `UsuarioOut` no tiene `password_hash`, así que no puede filtrarse. |
| Transversal | `security.py` | Hash de contraseñas y creación del JWT. |
| Infraestructura | `config.py`, `database.py`, `main.py` | Lee el `.env`, crea la conexión y monta la aplicación. |

**Por qué así:** si mañana cambia la BD, se toca el repositorio y nada más. Si cambia una regla, se toca el servicio. Es la misma idea de la app Flutter (D-08), en versión más simple.

## 3. Por qué el email se comprueba en el servicio y además hay UNIQUE

- La comprobación del servicio sirve para dar un **409 claro** ("Ese email ya está registrado") en el caso normal, en lugar de un error 500.
- El `UNIQUE` de la base de datos es la **garantía real**. Si dos registros con el mismo email llegan a la vez, los dos pasan la comprobación del servicio, pero la BD solo deja entrar a uno. El otro provoca un `IntegrityError` (código SQLSTATE `23505`), que el servicio captura y convierte también en 409.
- Solo se trata como "email repetido" el código `23505`. Cualquier otro error de integridad no se disfraza de 409.
- Hay un test que simula esta carrera (`test_registro_unique_de_la_bd_como_ultima_red_devuelve_409`).

## 4. Por qué hash y no cifrado

- **Cifrar** es reversible: con la clave se recupera la contraseña. Si se filtran la tabla y la clave, se leen todas.
- **Hashear** es de una sola dirección. En el login no se descifra nada: se calcula el hash de lo que escribe el usuario y se compara.
- Se usa **Argon2** (`pwdlib`, lo que recomienda la documentación de FastAPI): lleva sal aleatoria, así que la misma contraseña da hashes distintos en dos usuarios, y es lento a propósito, lo que encarece los ataques de fuerza bruta.

## 5. Qué lleva el JWT

Un JWT son tres partes (cabecera, carga y firma) codificadas en Base64. Lleva:

- `sub`: el id (UUID) del usuario.
- `exp`: cuándo caduca (30 minutos después de emitirse).
- La **firma** con `JWT_SECRET_KEY` (HS256).

La carga **no está cifrada**, solo firmada: cualquiera puede leerla, pero nadie puede modificarla sin la clave. Por eso no lleva ni contraseñas ni datos sensibles.

## 6. Seguridad en el login

- **Mismo mensaje** (401, "Email o contraseña incorrectos.") falle el email o la contraseña, para no revelar qué emails existen.
- Si el email no existe se verifica igualmente contra un `DUMMY_HASH`, para que la respuesta tarde lo mismo y no se pueda enumerar emails midiendo tiempos (técnica que recoge el tutorial oficial de FastAPI).
- Los emails se normalizan (`strip` y minúsculas) para que `A@x.com` y `a@x.com` no sean dos cuentas.

## 7. Por qué la API usa `simplesample_api` y no `postgres`

Mínimo privilegio (D-12). `postgres` es superusuario: puede borrar tablas, crear roles o tocar otras bases. `simplesample_api` solo puede `SELECT`, `INSERT`, `UPDATE` y `DELETE` filas. Si alguien consiguiera colar una consulta, no podría destruir el esquema. Además, las consultas son parametrizadas (SQLAlchemy no concatena el texto del usuario en el SQL), contra la inyección SQL.

## 8. Secretos

La URL de la BD (con la contraseña) y la clave del JWT se leen del `.env` con `pydantic-settings`. `.env` está en el `.gitignore` y el repositorio es público; en Git solo está `.env.example`, con marcadores de relleno.

## 9. Pruebas

`pytest` con `TestClient` sobre la BD real: registro correcto, email repetido (409), email inválido (422), login correcto, login incorrecto (401), la última red del `UNIQUE` y `/salud`. Antes y después de cada prueba se borran los usuarios cuyo email empieza por `pytest-`, así que no queda basura.

## 10. Decisión de diseño: el login recibe JSON y no el formulario OAuth2

**Decisión (3 de diciembre de 2026, confirmada por Manu):** `POST /auth/login` recibe un cuerpo JSON con `email` y `password`, en lugar del formulario `OAuth2PasswordRequestForm` (campos `username` y `password`) que usa el tutorial de FastAPI.

**Motivos:**
- El cliente es una app Flutter que ya envía JSON al resto de endpoints, como `/auth/registro`. Mantener un solo formato evita código especial solo para el login.
- El identificador del usuario es el **email**. El formulario OAuth2 obliga a llamarlo `username`, lo que confunde.
- Evita una dependencia más (`python-multipart`, necesaria para leer formularios), que no se había aprobado.

**Coste:** el botón *Authorize* de Swagger está pensado para el flujo del formulario OAuth2 y no funciona con este login. El endpoint se prueba igual desde `/docs` con *Try it out*. Para proteger endpoints en el futuro, el cliente enviará el token en la cabecera `Authorization: Bearer <token>`.

**Qué se mantiene del tutorial oficial:** PyJWT, pwdlib con Argon2 y el hash de relleno contra ataques de tiempo.

## 11. Preguntas tipo tribunal

1. **¿Por qué el email se comprueba en el servicio si ya hay un UNIQUE?**
   El servicio da un 409 claro en el caso normal; el UNIQUE garantiza la unicidad cuando dos registros llegan a la vez.
2. **¿Por qué hash y no cifrado?**
   El hash no se puede deshacer; el cifrado sí, con la clave. Si se filtra la tabla, con hash el atacante solo puede probar contraseñas una a una.
3. **¿Qué lleva el JWT y por qué no se guarda ahí la contraseña?**
   Lleva `sub` y `exp`, firmados. La carga no está cifrada, cualquiera puede leerla, por lo que no puede llevar nada sensible.
4. **¿Por qué la API usa `simplesample_api` y no `postgres`?**
   Mínimo privilegio: si se compromete la API, solo puede leer y escribir filas, no destruir el esquema.
5. **¿Por qué el login devuelve el mismo error si falla el email o la contraseña?**
   Para no revelar qué emails están registrados; además se verifica contra un hash de relleno para que el tiempo de respuesta tampoco lo delate.
