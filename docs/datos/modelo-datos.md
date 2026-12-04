# Modelo de datos — SimpleSample

Diseñado en el Sprint 2. 12 tablas. Base del diagrama ER de la memoria v2.0 (`docs/sprint2/diagramas/modelo_datos_er.png`) y del esquema de PostgreSQL (`bd/schema.sql`).

## Módulo de creación

### USUARIO
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| nombre | string | |
| email | string | único |
| password_hash | string | nunca se guarda la contraseña en claro |
| es_publico | boolean | RF-07: perfil público o privado (público por defecto) |
| created_at | timestamp | |

### SAMPLE
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| usuario_id | uuid | FK → USUARIO |
| nombre | string | |
| duracion_seg | float | |
| storage_path | string | ruta del archivo de audio en el servidor |
| es_publico | boolean | controla si aparece en el foro |
| created_at | timestamp | |

### PROYECTO
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| usuario_id | uuid | FK → USUARIO |
| nombre | string | |
| tipo | string | `proyecto` o `base_ritmo` |
| tempo_bpm | int | |
| compas | string | ej. "4/4" |
| updated_at | timestamp | |
| created_at | timestamp | |

### PISTA
Cada instrumento dentro de un proyecto. Puede tener un sample asignado o no (instrumento grabado en directo).

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| proyecto_id | uuid | FK → PROYECTO |
| sample_id | uuid | FK → SAMPLE, nullable |
| nombre | string | |
| orden | int | posición en la mezcla |
| volumen | float | |
| reverb | float | nivel de reverb, de 0 a 1 (efectos, objetivo obligatorio del anteproyecto) |
| filtro_corte_hz | float | frecuencia de corte del filtro, nullable si no hay filtro |

### PASO_SECUENCIADOR
Cada celda del grid del secuenciador. Se guarda al guardar el proyecto. UNIQUE (pista_id, posicion): la BD impide dos pasos en la misma casilla.

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| pista_id | uuid | FK → PISTA |
| posicion | int | columna en el grid (0-based, 0 a 63) |
| activo | boolean | celda encendida o apagada |
| velocidad | float | intensidad del golpe |

---

## Módulo del foro

### PUBLICACION
Puede referenciar un sample o un proyecto, pero no los dos a la vez (ambos son nullable). Si los dos son null, es una publicación de solo texto. Los tres tipos salen del menú del botón "+".

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| usuario_id | uuid | FK → USUARIO |
| sample_id | uuid | FK → SAMPLE, nullable |
| proyecto_id | uuid | FK → PROYECTO, nullable |
| titulo | string | |
| descripcion | string | |
| created_at | timestamp | |

### COMENTARIO
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| publicacion_id | uuid | FK → PUBLICACION |
| usuario_id | uuid | FK → USUARIO |
| texto | string | |
| created_at | timestamp | |

### ME_GUSTA, GUARDADO, ESTRELLA
Las tres tienen la misma estructura: id propio como PK (criterio del tutor, una PK simple por tabla) y UNIQUE (usuario_id, publicacion_id), que es lo que impide realizar la misma acción dos veces.

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| usuario_id | uuid | FK → USUARIO |
| publicacion_id | uuid | FK → PUBLICACION |

### SEGUIMIENTO (RF-08)
Relación N:M de USUARIO consigo mismo. id propio como PK, UNIQUE (seguidor_id, seguido_id) y CHECK para no seguirse a uno mismo.

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| seguidor_id | uuid | FK → USUARIO |
| seguido_id | uuid | FK → USUARIO |

### REPORTE (RF-09)
Reporte de contenido (posible copyright). Un usuario reporta una publicación una sola vez (UNIQUE).

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| usuario_id | uuid | FK → USUARIO (quien reporta) |
| publicacion_id | uuid | FK → PUBLICACION |
| motivo | string | copyright, ofensivo, spam u otro |
| detalle | string | nullable |
| estado | string | pendiente, revisado o retirado |

**ESTRELLA** es además la base del ranking: ordenar publicaciones por `COUNT(estrella.publicacion_id)` da el ranking global. Dentro del buscador de samples en un proyecto, se filtra por `sample_id IS NOT NULL` y se ordena igual.

---

## Decisiones de diseño

- La media de valoración no se guarda: se calcula en la API con `COUNT`. Así siempre es exacta.
- El estado del secuenciador no es una entidad independiente: pertenece al proyecto y se guarda con él.
- `storage_path` en SAMPLE apunta al archivo de audio en el servidor (Railway + sistema de ficheros, o un bucket S3-compatible si se escala).
- Una base de ritmo es un PROYECTO con `tipo = base_ritmo`. Para usarla en otro proyecto se exporta a WAV como SAMPLE (un loop) y se añade como PISTA; no se anidan proyectos.
- Pendiente de decidir al diseñar el editor: dónde se guarda el audio exportado de un proyecto publicado (campo `audio_path` en PUBLICACION o en PROYECTO).
- La tabla del "me gusta" se llama ME_GUSTA y no LIKE porque LIKE es palabra reservada de SQL.
- PUBLICACION lleva una restricción CHECK para que sample_id y proyecto_id no tengan valor a la vez.
- Redundancia consciente (3FN): cuando una publicación adjunta un sample, su usuario_id coincide con el dueño del sample, porque solo se pueden publicar samples propios (una vez publicado, cualquiera puede usarlo). Se mantiene porque las publicaciones de solo texto necesitan su autor; la regla la comprueba la API.
- Script SQL probado en PostgreSQL 16: `bd/schema.sql`, `bd/roles.sql`, `bd/seed.sql` y `bd/pruebas.sql`.
- Todas las tablas tienen un id UUID como PK simple (criterio del tutor). La unicidad de las acciones (me gusta, guardar, estrella, seguir, paso por casilla) la garantiza un UNIQUE sobre la pareja de claves ajenas, sin lógica adicional en la API.
- Índices extra sobre publicacion_id en ESTRELLA y ME_GUSTA: el índice del UNIQUE empieza por usuario_id y no sirve para contar por publicación.
