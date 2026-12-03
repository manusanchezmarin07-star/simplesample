-- =============================================================================
-- SimpleSample · Usuario de la API con permisos mínimos
--
-- La API no se conecta como superusuario: si alguien llegara a colar una
-- consulta, este usuario no podría borrar tablas, crear otras ni tocar otras
-- bases de datos. Es la parte de seguridad que vive en la propia BD; la otra
-- mitad (consultas parametrizadas contra la inyección SQL) está en la API.
--
-- La contraseña NO se escribe en este fichero, porque el repositorio es público.
-- Se pasa al ejecutarlo:
--   psql -d simplesample -v api_password="'la-contraseña'" -f roles.sql
-- =============================================================================

CREATE ROLE simplesample_api LOGIN PASSWORD :api_password;

-- Puede conectarse y usar el esquema, pero no crear objetos en él.
GRANT CONNECT ON DATABASE simplesample TO simplesample_api;
GRANT USAGE ON SCHEMA public TO simplesample_api;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Solo lectura y escritura de filas: sin DROP, ALTER ni TRUNCATE.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO simplesample_api;
