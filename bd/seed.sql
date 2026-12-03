-- =============================================================================
-- SimpleSample · Datos de ejemplo para la demo del Sprint 2
--
-- UUID fijos y fáciles de leer para poder referirlos en la demo y en Swagger.
-- Los password_hash NO son hashes reales: son marcadores para datos de prueba.
--   psql -d simplesample -f seed.sql
-- =============================================================================

BEGIN;

INSERT INTO usuario (id, nombre, email, password_hash) VALUES
    ('11111111-1111-1111-1111-111111111111', 'Manu',  'manu@ejemplo.com',  'hash-de-prueba-no-valido'),
    ('22222222-2222-2222-2222-222222222222', 'Héctor', 'hector@ejemplo.com', 'hash-de-prueba-no-valido');

INSERT INTO sample (id, usuario_id, nombre, duracion_seg, storage_path, es_publico) VALUES
    ('a0000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Bombo casero',       0.450, 'samples/1111/bombo_casero.wav', TRUE),
    ('a0000000-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'Caja de la guitarra', 0.320, 'samples/1111/caja_guitarra.wav', TRUE),
    ('a0000000-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'Do del piano',        2.800, 'samples/1111/do_piano.wav', FALSE),
    ('a0000000-0000-0000-0000-000000000004', '22222222-2222-2222-2222-222222222222', 'Palmas',              0.250, 'samples/2222/palmas.wav', TRUE);

INSERT INTO proyecto (id, usuario_id, nombre, tipo, tempo_bpm, compas) VALUES
    ('b0000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Mi beat de verano', 'base_ritmo', 95, '4/4'),
    ('b0000000-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'Boceto con piano',  'proyecto',  120, '3/4');

-- El hi-hat usa las palmas de Héctor: un sample público de otro usuario.
-- La pista de voz no tiene sample: se grabó en directo.
INSERT INTO pista (id, proyecto_id, sample_id, nombre, orden, volumen, reverb, filtro_corte_hz) VALUES
    ('c0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'Bombo',  0, 0.90, 0.00, NULL),
    ('c0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000002', 'Caja',   1, 0.80, 0.20, NULL),
    ('c0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000004', 'Hi-hat', 2, 0.60, 0.00, 8000),
    ('c0000000-0000-0000-0000-000000000004', 'b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000003', 'Piano',  0, 0.80, 0.35, NULL),
    ('c0000000-0000-0000-0000-000000000005', 'b0000000-0000-0000-0000-000000000002', NULL,                                   'Voz',    1, 0.70, 0.10, NULL);

-- Un compás de 16 pasos por pista de la base de ritmo, con el patrón clásico:
-- bombo en cada tiempo, caja en el 2 y el 4, hi-hat en cada corchea.
-- El ::uuid es necesario: dentro de un UNION, PostgreSQL trata el texto suelto
-- como text y no lo convierte solo al tipo de la columna.
INSERT INTO paso_secuenciador (pista_id, posicion, activo)
SELECT 'c0000000-0000-0000-0000-000000000001'::uuid, p, p % 4 = 0 FROM generate_series(0, 15) AS p
UNION ALL
SELECT 'c0000000-0000-0000-0000-000000000002'::uuid, p, p IN (4, 12) FROM generate_series(0, 15) AS p
UNION ALL
SELECT 'c0000000-0000-0000-0000-000000000003'::uuid, p, p % 2 = 0 FROM generate_series(0, 15) AS p;

-- Una publicación de cada tipo: sample, proyecto y solo texto.
INSERT INTO publicacion (id, usuario_id, sample_id, proyecto_id, titulo, descripcion, created_at) VALUES
    ('d0000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'a0000000-0000-0000-0000-000000000001', NULL,
     'Bombo grabado con una caja de cartón', 'Libre para usarlo en vuestros beats.', now() - interval '2 days'),
    ('d0000000-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', NULL, 'b0000000-0000-0000-0000-000000000001',
     'Mi beat de verano', 'Primera base de ritmo hecha entera con sonidos de casa.', now() - interval '1 day'),
    ('d0000000-0000-0000-0000-000000000003', '22222222-2222-2222-2222-222222222222', NULL, NULL,
     '¿Qué micro usáis para grabar guitarra?', 'Estoy empezando y no sé por dónde tirar.', now() - interval '3 hours');

INSERT INTO comentario (publicacion_id, usuario_id, texto) VALUES
    ('d0000000-0000-0000-0000-000000000002', '22222222-2222-2222-2222-222222222222', 'Las palmas quedan genial en el hi-hat.'),
    ('d0000000-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'Con el del móvil y la interfaz ya se consigue mucho.');

INSERT INTO estrella (usuario_id, publicacion_id) VALUES
    ('22222222-2222-2222-2222-222222222222', 'd0000000-0000-0000-0000-000000000001'),
    ('22222222-2222-2222-2222-222222222222', 'd0000000-0000-0000-0000-000000000002'),
    ('11111111-1111-1111-1111-111111111111', 'd0000000-0000-0000-0000-000000000003');

INSERT INTO me_gusta (usuario_id, publicacion_id) VALUES
    ('22222222-2222-2222-2222-222222222222', 'd0000000-0000-0000-0000-000000000002');

INSERT INTO guardado (usuario_id, publicacion_id) VALUES
    ('22222222-2222-2222-2222-222222222222', 'd0000000-0000-0000-0000-000000000001');

INSERT INTO seguimiento (seguidor_id, seguido_id) VALUES
    ('22222222-2222-2222-2222-222222222222', '11111111-1111-1111-1111-111111111111'),
    ('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222');

COMMIT;
