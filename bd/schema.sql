-- =============================================================================
-- SimpleSample · Esquema de la base de datos (PostgreSQL 13 o superior)
-- Sprint 2 · Diseño técnico. Fuente: docs/datos/modelo-datos.md
--
-- Se ejecuta sobre una base de datos vacía:
--   psql -d simplesample -f schema.sql
-- =============================================================================

-- Todo en una transacción: si una tabla falla, no queda un esquema a medias.
BEGIN;

-- -----------------------------------------------------------------------------
-- Módulo de creación
-- -----------------------------------------------------------------------------

-- Las claves primarias son UUID y no números consecutivos: así la app puede
-- crear un proyecto sin conexión (SQLite local) y subirlo después sin que su id
-- choque con el de otro usuario, y los ids no revelan cuántos registros hay.
-- gen_random_uuid() viene de serie en PostgreSQL desde la versión 13.

CREATE TABLE usuario (
    id             UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    nombre         VARCHAR(50)  NOT NULL,
    email          VARCHAR(254) NOT NULL UNIQUE,  -- 254: longitud máxima práctica de un correo
    -- Nunca la contraseña en claro: la API guarda solo su hash (bcrypt o argon2).
    password_hash  TEXT         NOT NULL,
    -- RF-07: perfil público o privado. Público por defecto porque el foro
    -- es la parte social; lo que se protege por defecto son los samples.
    es_publico     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE sample (
    id            UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id    UUID          NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    nombre        VARCHAR(100)  NOT NULL,
    duracion_seg  NUMERIC(6, 3) NOT NULL CHECK (duracion_seg > 0),
    -- El audio no se guarda en la BD (ocuparía mucho y la haría lenta):
    -- aquí solo va la ruta del archivo en el almacenamiento del servidor.
    storage_path  TEXT          NOT NULL,
    -- Privado por defecto (privacidad desde el diseño, memoria v1.0, 5.1).
    es_publico    BOOLEAN       NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE TABLE proyecto (
    id          UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id  UUID         NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    nombre      VARCHAR(100) NOT NULL,
    -- Una base de ritmo es un proyecto más; solo cambia qué modos ofrece el editor.
    tipo        VARCHAR(12)  NOT NULL DEFAULT 'proyecto'
                CHECK (tipo IN ('proyecto', 'base_ritmo')),
    -- Margen amplio (30-300) para no bloquear tempos raros; la app ofrece 60-200.
    tempo_bpm   SMALLINT     NOT NULL DEFAULT 120 CHECK (tempo_bpm BETWEEN 30 AND 300),
    -- Formato "numerador/denominador", por ejemplo 4/4, 3/4 o 6/8.
    compas      VARCHAR(5)   NOT NULL DEFAULT '4/4'
                CHECK (compas ~ '^[0-9]{1,2}/(1|2|4|8|16)$'),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Cada instrumento de un proyecto. Si no tiene sample es una pista grabada en
-- directo, por eso sample_id admite NULL.
CREATE TABLE pista (
    id               UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    proyecto_id      UUID         NOT NULL REFERENCES proyecto (id) ON DELETE CASCADE,
    -- Si el dueño borra el sample, la pista sigue existiendo pero se queda sin
    -- sonido (SET NULL), en vez de desaparecer del proyecto (CASCADE).
    sample_id        UUID         REFERENCES sample (id) ON DELETE SET NULL,
    nombre           VARCHAR(50)  NOT NULL,
    orden            SMALLINT     NOT NULL CHECK (orden >= 0),
    volumen          NUMERIC(3, 2) NOT NULL DEFAULT 0.80 CHECK (volumen BETWEEN 0 AND 1),
    -- Efectos (objetivo obligatorio del anteproyecto). 0 = sin reverb.
    reverb           NUMERIC(3, 2) NOT NULL DEFAULT 0 CHECK (reverb BETWEEN 0 AND 1),
    -- NULL = sin filtro. El rango es el del oído humano (20 Hz - 20 kHz).
    filtro_corte_hz  INTEGER      CHECK (filtro_corte_hz BETWEEN 20 AND 20000),
    -- Dos pistas no pueden ocupar la misma posición en la mezcla.
    UNIQUE (proyecto_id, orden)
);

-- Cada celda del grid del secuenciador.
CREATE TABLE paso_secuenciador (
    id         UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
    pista_id   UUID          NOT NULL REFERENCES pista (id) ON DELETE CASCADE,
    -- 0-based. Hasta 64 pasos = 4 compases de 16 semicorcheas.
    posicion   SMALLINT      NOT NULL CHECK (posicion BETWEEN 0 AND 63),
    activo     BOOLEAN       NOT NULL DEFAULT FALSE,
    -- Intensidad del golpe (la "velocity" de una caja de ritmos), de 0 a 1.
    velocidad  NUMERIC(3, 2) NOT NULL DEFAULT 1 CHECK (velocidad BETWEEN 0 AND 1),
    -- Dos pasos no pueden ocupar la misma casilla de la misma pista.
    CONSTRAINT paso_unico_por_casilla UNIQUE (pista_id, posicion)
);

-- -----------------------------------------------------------------------------
-- Módulo del foro
-- -----------------------------------------------------------------------------

-- Una publicación adjunta un sample, un proyecto o nada (solo texto).
-- Decisión consciente de diseño (3FN): cuando hay sample, usuario_id coincide
-- con el dueño del sample, porque solo se pueden publicar samples propios.
-- Es una pequeña redundancia que se mantiene porque las publicaciones de solo
-- texto necesitan igualmente su autor. Esa regla la comprueba la API.
CREATE TABLE publicacion (
    id           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id   UUID         NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    -- Si se borra lo adjuntado, la publicación pierde su sentido y se borra.
    sample_id    UUID         REFERENCES sample (id) ON DELETE CASCADE,
    proyecto_id  UUID         REFERENCES proyecto (id) ON DELETE CASCADE,
    titulo       VARCHAR(100) NOT NULL,
    descripcion  TEXT,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    -- Nunca las dos cosas a la vez.
    CONSTRAINT publicacion_un_solo_adjunto
        CHECK (sample_id IS NULL OR proyecto_id IS NULL)
);

CREATE TABLE comentario (
    id              UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
    publicacion_id  UUID          NOT NULL REFERENCES publicacion (id) ON DELETE CASCADE,
    usuario_id      UUID          NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    -- btrim evita comentarios hechos solo de espacios.
    texto           VARCHAR(1000) NOT NULL CHECK (length(btrim(texto)) > 0),
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT now()
);

-- ME_GUSTA, GUARDADO y ESTRELLA comparten estructura. Cada tabla tiene su
-- propio id como clave primaria (criterio del tutor: una PK simple por tabla) y
-- además un UNIQUE sobre la pareja (usuario, publicación), que es lo que impide
-- dar dos veces lo mismo.
-- La tabla se llama me_gusta porque LIKE es palabra reservada de SQL.
-- El número de likes o estrellas no se guarda en ningún sitio: se cuenta al
-- consultar (COUNT), así nunca se desincroniza.
CREATE TABLE me_gusta (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id      UUID        NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    publicacion_id  UUID        NOT NULL REFERENCES publicacion (id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT me_gusta_una_vez UNIQUE (usuario_id, publicacion_id)
);

CREATE TABLE guardado (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id      UUID        NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    publicacion_id  UUID        NOT NULL REFERENCES publicacion (id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT guardado_una_vez UNIQUE (usuario_id, publicacion_id)
);

-- Base del ranking: ORDER BY COUNT(estrellas).
CREATE TABLE estrella (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id      UUID        NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    publicacion_id  UUID        NOT NULL REFERENCES publicacion (id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT estrella_una_vez UNIQUE (usuario_id, publicacion_id)
);

-- RF-08: seguimiento entre usuarios. Relación N:M de USUARIO consigo mismo.
CREATE TABLE seguimiento (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    seguidor_id  UUID        NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    seguido_id   UUID        NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT seguimiento_una_vez UNIQUE (seguidor_id, seguido_id),
    CONSTRAINT seguimiento_no_a_si_mismo CHECK (seguidor_id <> seguido_id)
);

-- RF-09: reporte de contenido (posible copyright). Es lo que permite retirar
-- contenido ilícito en cuanto se conoce, como exige la LSSI (memoria v1.0, 5.1).
CREATE TABLE reporte (
    id              UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id      UUID         NOT NULL REFERENCES usuario (id) ON DELETE CASCADE,
    publicacion_id  UUID         NOT NULL REFERENCES publicacion (id) ON DELETE CASCADE,
    motivo          VARCHAR(20)  NOT NULL
                    CHECK (motivo IN ('copyright', 'ofensivo', 'spam', 'otro')),
    detalle         VARCHAR(1000),
    estado          VARCHAR(20)  NOT NULL DEFAULT 'pendiente'
                    CHECK (estado IN ('pendiente', 'revisado', 'retirado')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    -- Un usuario reporta una misma publicación una sola vez.
    UNIQUE (usuario_id, publicacion_id)
);

-- -----------------------------------------------------------------------------
-- Índices
-- -----------------------------------------------------------------------------
-- PostgreSQL crea índices para las PK y los UNIQUE, pero NO para las claves
-- ajenas. Estos cubren las consultas que más se van a repetir.

CREATE INDEX idx_sample_usuario       ON sample (usuario_id);
CREATE INDEX idx_proyecto_usuario     ON proyecto (usuario_id);
CREATE INDEX idx_pista_sample         ON pista (sample_id);
-- Feed del inicio: publicaciones más recientes primero, paginadas.
CREATE INDEX idx_publicacion_fecha    ON publicacion (created_at DESC);
CREATE INDEX idx_publicacion_usuario  ON publicacion (usuario_id);
CREATE INDEX idx_comentario_pub       ON comentario (publicacion_id, created_at);
-- Contar estrellas o likes de una publicación sin recorrer toda la tabla.
-- Los UNIQUE (usuario_id, publicacion_id) ya crean un índice, pero ordenado
-- primero por usuario: como una guía ordenada por apellido, no sirve para
-- buscar solo por el segundo campo.
CREATE INDEX idx_estrella_pub         ON estrella (publicacion_id);
CREATE INDEX idx_me_gusta_pub         ON me_gusta (publicacion_id);
CREATE INDEX idx_seguimiento_seguido  ON seguimiento (seguido_id);
CREATE INDEX idx_reporte_pendiente    ON reporte (estado) WHERE estado = 'pendiente';

-- -----------------------------------------------------------------------------
-- updated_at automático
-- -----------------------------------------------------------------------------
-- Lo pone la propia BD en cada UPDATE, así no depende de que la API se acuerde.

CREATE FUNCTION fijar_updated_at() RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_proyecto_updated_at
    BEFORE UPDATE ON proyecto
    FOR EACH ROW EXECUTE FUNCTION fijar_updated_at();

COMMIT;
