# Base de datos de SimpleSample

Scripts de PostgreSQL del Sprint 2 (probados en PostgreSQL 16). El modelo está explicado en `docs/datos/modelo-datos.md` y en las decisiones D-11 y D-12 de `docs/decisiones.md`.

## Orden de ejecución

Sobre una base de datos vacía llamada `simplesample`, con un usuario administrador (por ejemplo `postgres`):

```
createdb -U postgres simplesample
psql -U postgres -d simplesample -f schema.sql
psql -U postgres -d simplesample -v api_password="'TU-CONTRASEÑA'" -f roles.sql
psql -U postgres -d simplesample -f seed.sql      # datos de prueba (opcional)
psql -U postgres -d simplesample -f pruebas.sql   # comprueba que la BD rechaza lo prohibido
```

- `schema.sql` crea las 12 tablas en una sola transacción: si algo falla, no queda un esquema a medias.
- `roles.sql` crea el usuario `simplesample_api`, que solo puede leer y escribir filas (sin DROP, ALTER ni TRUNCATE). La contraseña se pasa al ejecutarlo y no se escribe en ningún fichero, porque el repositorio es público.
- `seed.sql` mete datos de ejemplo. Sus `password_hash` son marcadores, no hashes reales, así que esos usuarios no pueden iniciar sesión.
- `pruebas.sql` intenta operaciones prohibidas (dos estrellas a lo mismo, seguirse a uno mismo, un compás 7/5...) y muestra que la base de datos las rechaza.

En Windows, si `psql` no se reconoce, está en `C:\Program Files\PostgreSQL\<versión>\bin`, que hay que añadir al PATH o usar con la ruta completa.
