-- =============================================================================
-- SimpleSample · Comprobaciones del esquema
-- Cada bloque intenta algo que la BD debe rechazar. Si una restricción falla,
-- el SAVEPOINT deshace solo ese intento y el script sigue con el siguiente.
--   psql -d simplesample -f pruebas.sql
-- =============================================================================

\echo '--- Feed: publicaciones con su número de estrellas, más recientes primero ---'
SELECT p.titulo,
       u.nombre AS autor,
       CASE WHEN p.sample_id IS NOT NULL THEN 'sample'
            WHEN p.proyecto_id IS NOT NULL THEN 'proyecto'
            ELSE 'texto' END AS tipo,
       COUNT(e.usuario_id) AS estrellas
FROM publicacion p
JOIN usuario u ON u.id = p.usuario_id
LEFT JOIN estrella e ON e.publicacion_id = p.id
GROUP BY p.id, u.nombre
ORDER BY p.created_at DESC
LIMIT 20 OFFSET 0;

\echo '--- Patrón del secuenciador de "Mi beat de verano" (x = paso activo) ---'
SELECT pi.nombre,
       string_agg(CASE WHEN ps.activo THEN 'x' ELSE '.' END, '' ORDER BY ps.posicion) AS patron
FROM pista pi
JOIN paso_secuenciador ps ON ps.pista_id = pi.id
WHERE pi.proyecto_id = 'b0000000-0000-0000-0000-000000000001'
GROUP BY pi.nombre, pi.orden
ORDER BY pi.orden;

\echo '--- Restricciones: cada intento siguiente DEBE dar error ---'
BEGIN;

SAVEPOINT s;
\echo '1. Dar dos veces estrella a la misma publicación'
INSERT INTO estrella (usuario_id, publicacion_id) VALUES ('22222222-2222-2222-2222-222222222222', 'd0000000-0000-0000-0000-000000000001');
ROLLBACK TO SAVEPOINT s;

\echo '2. Publicación con sample y proyecto a la vez'
INSERT INTO publicacion (usuario_id, sample_id, proyecto_id, titulo)
VALUES ('11111111-1111-1111-1111-111111111111', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'Doble');
ROLLBACK TO SAVEPOINT s;

\echo '3. Seguirse a uno mismo'
INSERT INTO seguimiento (seguidor_id, seguido_id) VALUES ('11111111-1111-1111-1111-111111111111', '11111111-1111-1111-1111-111111111111');
ROLLBACK TO SAVEPOINT s;

\echo '4. Tempo fuera de rango'
UPDATE proyecto SET tempo_bpm = 999 WHERE id = 'b0000000-0000-0000-0000-000000000001';
ROLLBACK TO SAVEPOINT s;

\echo '5. Compás con denominador imposible (7/5)'
UPDATE proyecto SET compas = '7/5' WHERE id = 'b0000000-0000-0000-0000-000000000001';
ROLLBACK TO SAVEPOINT s;

\echo '6. Dos pasos en la misma casilla del secuenciador'
INSERT INTO paso_secuenciador (pista_id, posicion) VALUES ('c0000000-0000-0000-0000-000000000001', 0);
ROLLBACK TO SAVEPOINT s;

\echo '7. Email repetido'
INSERT INTO usuario (nombre, email, password_hash) VALUES ('Otro', 'manu@ejemplo.com', 'x');
ROLLBACK TO SAVEPOINT s;

\echo '8. Seguir dos veces a la misma persona'
INSERT INTO seguimiento (seguidor_id, seguido_id) VALUES ('22222222-2222-2222-2222-222222222222', '11111111-1111-1111-1111-111111111111');
ROLLBACK TO SAVEPOINT s;

\echo '9. Comentario vacío'
INSERT INTO comentario (publicacion_id, usuario_id, texto)
VALUES ('d0000000-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', '   ');
ROLLBACK TO SAVEPOINT s;

ROLLBACK;

\echo '--- Borrar un sample deja la pista sin sonido, pero no la borra (SET NULL) ---'
BEGIN;
DELETE FROM sample WHERE id = 'a0000000-0000-0000-0000-000000000004';
SELECT nombre, sample_id FROM pista WHERE id = 'c0000000-0000-0000-0000-000000000003';
ROLLBACK;

\echo '--- updated_at se actualiza solo ---'
BEGIN;
SELECT updated_at AS antes FROM proyecto WHERE id = 'b0000000-0000-0000-0000-000000000002';
SELECT pg_sleep(0.01);
UPDATE proyecto SET tempo_bpm = 100 WHERE id = 'b0000000-0000-0000-0000-000000000002';
SELECT updated_at AS despues FROM proyecto WHERE id = 'b0000000-0000-0000-0000-000000000002';
ROLLBACK;
