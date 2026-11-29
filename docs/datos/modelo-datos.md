# Modelo de datos — SimpleSample

Diseñado en el Sprint 2. Base para el diagrama ER de la memoria v2.0 y para las migraciones de PostgreSQL.

## Módulo de creación

### USUARIO
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| nombre | string | |
| email | string | único |
| password_hash | string | nunca se guarda la contraseña en claro |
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

### PASO_SECUENCIADOR
Cada celda del grid del secuenciador. Se guarda al guardar el proyecto.

| Campo | Tipo | Notas |
|---|---|---|
| id | uuid | PK |
| pista_id | uuid | FK → PISTA |
| posicion | int | columna en el grid (0-based) |
| activo | boolean | celda encendida o apagada |
| velocidad | float | intensidad del golpe |

---

## Módulo del foro

### PUBLICACION
Puede referenciar un sample o un proyecto, pero no los dos a la vez (ambos son nullable).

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

### LIKE, GUARDADO, ESTRELLA
Las tres tienen la misma estructura. La PK es la combinación de las dos FKs: un usuario solo puede realizar cada acción una vez por publicación.

| Campo | Tipo | Notas |
|---|---|---|
| usuario_id | uuid | FK → USUARIO |
| publicacion_id | uuid | FK → PUBLICACION |

**ESTRELLA** es además la base del ranking: ordenar publicaciones por `COUNT(estrella.publicacion_id)` da el ranking global. Dentro del buscador de samples en un proyecto, se filtra por `sample_id IS NOT NULL` y se ordena igual.

---

## Decisiones de diseño

- La media de valoración no se guarda: se calcula en la API con `COUNT`. Así siempre es exacta.
- El estado del secuenciador no es una entidad independiente: pertenece al proyecto y se guarda con él.
- `storage_path` en SAMPLE apunta al archivo de audio en el servidor (Railway + sistema de ficheros, o un bucket S3-compatible si se escala).
- Las tablas LIKE/GUARDADO/ESTRELLA no tienen `id` propio para forzar la unicidad a nivel de BD sin lógica adicional en la API.
