# Registro de decisiones técnicas

Cada decisión importante se apunta aquí con su fecha, qué se decidió, por qué y qué alternativas se descartaron. Sirve para que ninguna conversación con la IA la contradiga y como material directo para la memoria.

## D-01. Flutter como framework
**Fecha:** septiembre 2026
**Decisión:** desarrollar con Flutter y Dart.
**Motivo:** un único código para Windows, Android e iOS, encaja con el ciclo de DAM, rendimiento nativo y curva de aprendizaje asumible.
**Descartadas:** aplicación web con Electron (peor latencia de audio) y C++ con JUCE (curva de aprendizaje excesiva para un curso).

## D-02. Plataformas (revisada)
**Fecha:** septiembre 2026 · **Revisión:** 3 de diciembre de 2026 (Sprint 2)
**Decisión:** Windows y Android como plataformas garantizadas. iOS, que era objetivo opcional, sale del alcance (Won't en MoSCoW) y queda como línea futura.
**Motivo:** compilar para iOS requiere macOS (se usaría GitHub Actions) y sin cuenta de pago la app caduca a los 7 días en el iPhone. Al revisar el calendario de los sprints 3 y 4 no compensa ese coste con presupuesto cero.

## D-03. Backend (cerrada)
**Fecha original:** septiembre 2026 · **Revisiones:** octubre 2026 (Supabase pasa a pendiente) y noviembre 2026 (Sprint 2, se cierra)
**Decisión:** Python + FastAPI como framework de la API REST, PostgreSQL como SGBD, desplegado en Railway (plan gratuito).
**Motivo:** el profesor indicó en el kick-off que no era conveniente usar Supabase sin entender la arquitectura por capas, ya que mezclaba responsabilidades. Construir la API propia obliga a diseñar el modelo relacional, los endpoints y la autenticación de forma explícita, lo que es más didáctico para DAM y demostrable ante el tribunal. Python se elige porque ya se trabaja en el ciclo, lo que reduce la curva de aprendizaje. FastAPI genera documentación OpenAPI automática (Swagger UI), que cubre directamente el entregable CE.h del Sprint 2. Railway ofrece despliegue gratuito sin gestión de servidores.
**Descartadas:** Supabase (mezcla capas, el profesor lo desaconsejó), Firebase (exige plan de pago para Storage), Node.js + Express (Python ya se conoce del ciclo y FastAPI aporta más valor en la demo).
**Pendiente de revisar (1 de diciembre de 2026):** el plan Free de Railway da 1 $ de uso al mes, duerme los servicios tras unos minutos sin tráfico y limita a 0,5 GB de RAM y 0,5 GB de volumen por servicio (docs.railway.com/pricing/free-plan). Basta para desarrollar y para una demo, pero no para tener la API siempre encendida (eso es el plan Hobby, 5 $/mes). Mientras se decide: demos del Sprint 2 en local (PostgreSQL + FastAPI en el PC) y decisión de despliegue en el Sprint 3. Recogido como riesgo en la memoria v2.0 (apartado 2.2).

## D-04. Audio
**Fecha:** septiembre 2026
**Decisión:** flutter_soloud para reproducción y efectos, record para la grabación.
**Motivo:** baja latencia, control de la velocidad de reproducción (base del modo teclado) y filtros incluidos.
**Pendiente de validar:** latencia real en Android. La prueba de concepto del Sprint 1 solo ejecutó la app base de Flutter en Windows; la integración de estos paquetes se valida al empezar el desarrollo del audio.
**Dato comprobado (pub.dev, octubre 2026):** record exige Android API 23 como mínimo; flutter_soloud, API 21. Por eso el mínimo del proyecto es Android 6.0 (API 23).

## D-05. Presupuesto cero
**Fecha:** septiembre 2026
**Decisión:** todas las herramientas gratuitas o en plan gratuito. Distribución por GitHub Releases, sin Google Play ni App Store.

## D-06. Estrategia de ramas (revisada)
**Fecha:** noviembre 2026 · **Revisión:** noviembre 2026, tras la explicación del profesor
**Decisión:** Git Flow.
- `main`: rama principal del repositorio. Solo recibe lo entregado al final de cada sprint y las correcciones urgentes.
- `develop`: rama de integración. De ella salen las ramas de cada tarea del sprint y a ella vuelven mediante pull request.
- `feature/<nº-issue>-<descripcion>`: una rama corta por historia de usuario del tablero Kanban. Igual para `docs/...` y `chore/...`.
- Cierre de sprint: pull request de `develop` a `main` y etiqueta de versión en `main` (`v0.1.0` Sprint 1, `v0.2.0` Sprint 2, `v0.3.0` Sprint 3, `v1.0.0` versión final).
- `hotfix/<descripcion>`: si aparece un fallo en `main`, se crea desde `main`, se fusiona en `main` con versión de parche (`v0.1.1`...) y después en `develop`, para que las tareas en curso tengan la corrección.
**Versionado:** semántico, mayor.menor.parche.
**Motivo:** ramas cortas, fusiones pequeñas, trazabilidad con el Kanban y una rama `main` que siempre muestra la última versión entregada y estable.
**Descartadas:** una rama por sprint (acumula semanas de cambios sin integrar) y `develop` como rama principal (dejaba `main` sin uso hasta el final del curso).
**A tener en cuenta:** el repositorio es público, así que el plan gratuito permite proteger `main` con una regla de rama.

## D-07. Identidad visual
**Fecha:** noviembre 2026
**Decisión:** logo propio en blanco y negro: una S (Playfair Display Black) que proyecta hacia atrás y a la izquierda una sombra con forma de clave de sol (glifo de FreeSerif). Versión clara para documentos y versión oscura con esquinas redondeadas como icono de la app.
**Ficheros:** `assets/branding/simplesample_logo.svg|png` y `simplesample_icono.svg|png`.

## D-08. Arquitectura (revisada)
**Fecha original:** noviembre 2026 · **Revisión:** 29 de noviembre de 2026 (Sprint 2), a propuesta del profesor y tras comparar alternativas · **Confirmada:** 30 de noviembre de 2026, tras consultarlo en Stemdo
**Decisión:** arquitectura hexagonal pragmática (puertos y adaptadores) en la app Flutter, y arquitectura por capas simple (routers, servicios y repositorios) en la API FastAPI. Son dos proyectos distintos y se documentan con diagramas separados.

Estructura de la app, dentro de `lib/`:
- `domain/`: modelos, lógica pura (secuenciador, cuantización, recorte automático) y los **puertos**, que son interfaces abstractas con lo que el dominio necesita del exterior (reproducir y grabar audio, guardar y cargar samples y proyectos, autenticación, foro). No importa ningún paquete externo.
- `audio/`: adaptador que implementa los puertos de audio con flutter_soloud y record.
- `data/`: adaptadores que implementan los puertos de persistencia: cliente HTTP de la API REST y SQLite local.
- `presentation/`: pantallas, widgets y providers de Riverpod. Es quien conduce al dominio. Los providers hacen de punto de montaje: deciden qué adaptador concreto se inyecta en cada puerto.

**Regla de dependencias:** todo apunta hacia el dominio. `presentation/`, `audio/` y `data/` pueden importar `domain/`; `domain/` no importa a ninguno de ellos.
**Motivo:** SimpleSample tiene lógica propia (secuenciador, cuantización, recorte) que depende de un motor de audio externo. Aislar el dominio permite probar esa lógica sin cargar flutter_soloud, sustituir una librería cambiando solo un adaptador y explicar en la defensa por qué cada fichero está donde está. Es además una evolución pequeña de la versión anterior, ya que `audio/` y `data/` ya estaban separados; lo nuevo son las interfaces en el dominio. En la versión anterior se planteaba que el audio encajaría como un servicio de la capa de datos; ahora pasa a ser un adaptador propio. Además, Stemdo, la empresa de las prácticas, confirmó que la arquitectura hexagonal es la que usan en sus proyectos, así que trabajar con ella en el TFG prepara directamente para el periodo en empresa.
**Pragmática significa:** sin capa independiente de casos de uso. La lógica de aplicación vive en servicios del dominio y se crean puertos solo para lo que de verdad es externo. Tampoco hay carpeta `core/`: lo común vive en `domain/` o en el adaptador correspondiente.
**Coste estimado:** en Sprint 2 solo diseño y diagramas; en Sprint 3 unas pocas horas extra de interfaces y cableado con Riverpod, compensadas por tests más sencillos.
**Descartadas:** arquitectura por capas simple con MVVM (versión original de esta decisión; funciona, pero no obliga a aislar el dominio) y Clean Architecture estricta con casos de uso para todo (demasiado boilerplate para el tiempo disponible).

## D-09. Repositorio limpio
**Fecha:** noviembre 2026
**Decisión:** fuera del repositorio todo lo que es configuración local de cada equipo (`.idea/`, `*.iml`) y el servidor MCP de Supabase, que ya no se usa. El `.gitignore` pasa a ser el de una app Flutter en lugar del genérico de Dart.
**Motivo:** el repositorio es público y lo revisa el profesor; solo debe contener lo que hace falta para compilar, documentar y trabajar en el proyecto.

## D-10. Herramienta de diagramas
**Fecha:** 29 de noviembre de 2026
**Decisión:** los diagramas de arquitectura (CE.h) se hacen en Excalidraw, en ficheros `.excalidraw` editables guardados en el repositorio, y se exportan a PNG/SVG para la memoria.
**Motivo:** ya se domina la herramienta y permite iterar sobre una propuesta sin rehacerla desde cero. El ER sigue disponible en mermaid como respaldo.

## D-11. Claves de la base de datos
**Fecha:** 2 de diciembre de 2026
**Decisión:** todas las tablas tienen una clave primaria simple `id` de tipo UUID, generada con `gen_random_uuid()`. Las reglas de "una sola vez" (me gusta, guardado, estrella, seguimiento y paso por casilla del secuenciador) se garantizan con un UNIQUE sobre la pareja de claves ajenas.
**Motivo:** criterio del tutor (Javi): una clave primaria simple por tabla es mejor práctica que una compuesta; además encaja mejor con SQLAlchemy. UUID y no números consecutivos porque la app crea proyectos sin conexión en tres dispositivos distintos y luego los sincroniza: con `n+1`, dos dispositivos generarían el mismo id.
**Descartadas:** claves primarias compuestas en las tablas de acciones (versión inicial del esquema) e ids numéricos autoincrementales.

## D-12. Seguridad de la base de datos
**Fecha:** 2 de diciembre de 2026
**Decisión:** la API se conecta con un usuario propio (`simplesample_api`) que solo puede leer y escribir filas (sin DROP, ALTER ni TRUNCATE), y todas las consultas son parametrizadas a través de SQLAlchemy. Contraseñas solo como hash; claves (JWT, URL de la BD) en variables de entorno, nunca en el repositorio.
**Motivo:** defensa en dos capas contra la inyección SQL y contra errores propios: aunque alguien colara una consulta, no podría destruir el esquema. Comprobado en PostgreSQL 16 (`bd/roles.sql`, el usuario de la API no puede borrar tablas).

## D-13. Identidad cromática «Barniz»
**Fecha:** 2 de diciembre de 2026 · amplía D-07
**Decisión:** estética de madera de violín barnizada, con modo claro y oscuro.
- **Fondo:** degradado radial, como una lámpara sobre la madera. Claro: `#FAECD7` en el centro a `#E3BA85` en los bordes. Oscuro: `#45210E` a `#170D08`.
- **Superficies:** marfil `#FFF7E9` (claro) y `#29150D` (oscuro), con borde `#F0DCC0` / `#4A2A19`. Nunca blanco puro, para no deslumbrar.
- **Texto:** `#2A1007` y secundario `#7A5A44` (claro); `#F4E6D4` y secundario `#B89478` (oscuro). Títulos en oscuro: `#F6CE9C`.
- **Acento mínimo, solo en lo activo** (botón principal, "+", filtro y pestaña activos): nogal `#6B3E23` en claro, oro `#EAB06E` con halo suave en oscuro.
- **Tipografía:** ~~títulos en serif, Playfair Display; textos en una sans legible~~ → sustituida por D-14 (el serif queda solo en el logo).
- **Grabar** sigue en rojo, porque es el significado universal de "grabando".
**Motivo:** la madera es el material de los instrumentos acústicos que la app graba, y diferencia a SimpleSample de las apps de música en negro y neón. Inspirada en una propuesta generada con Gemini que gustó a Manu; los colores se han muestreado de esa imagen.
**Contraste (WCAG AA ≥ 4,5, comprobado):** texto principal sobre panel 16,8 (claro) y 14,2 (oscuro); secundario sobre panel 5,85 y 6,25; texto sobre acento 8,44 y 9,3. Regla: el texto secundario va siempre sobre paneles, nunca directamente sobre el borde tostado del fondo claro (bajaría a 3,4).
**Descartadas:** naranja de los bocetos (solo era de trabajo), paleta crema y terracota (demasiado parecida a la de Claude, poco propia) y degradados saturados aplicados a botones y cabeceras (artificial).
**Pendiente:** suavizar el halo y valorar una veta de madera muy sutil en el fondo; montarlo en Figma como variables con dos modos (si el plan Education lo permite) o como estilos.

## D-14. Dirección de interfaz «Taller»
**Fecha:** 2 de diciembre de 2026 · modifica la tipografía de D-13 (la paleta Barniz se mantiene)
**Decisión:** la interfaz deja el serif y las tarjetas marfil redondeadas y pasa a un estilo editorial de taller.
- **Tipografía:** Bricolage Grotesque para toda la interfaz; títulos de pantalla en minúscula terminados en punto de acento («laboratorio.»). JetBrains Mono solo para datos técnicos: BPM, duraciones, cents, contadores y etiquetas. El serif queda únicamente en el logo (D-07), que aparece en la cabecera del Foro.
- **Estructura:** sin tarjetas; listas separadas por filetes finos con una regla oscura al empezar cada bloque.
- **Navegación:** dock flotante con icono y nombre completo (Laboratorio, Foro, Biblioteca) y el + dentro del dock. En ordenador, barra superior con «+ Publicar».
- **Foro como foro:** caja «¿Qué estás creando hoy?», hilos con autor, etiqueta, texto, respuesta destacada y contador de respuestas; el audio va como adjunto.
- **Laboratorio como mesa de trabajo:** tres herramientas como piezas grandes y el proyecto abierto con sus pistas en franjas.
- **Pistas con madera:** cada pista tiene un tono de madera elegible entre siete (abeto, arce, cerezo, caoba, nogal, palosanto y ébano). Los carriles del editor siguen la maqueta de Gemini que gustó a Manu.
- **Grabadora con piano roll:** teclado vertical de dos octavas, melodía cantada como notas detectadas, afinador con cents y acciones «Quitar» / «Ajustar» sobre una nota.
**Motivo:** la combinación de serif y tarjetas marfil recordaba a la estética de Claude y la estructura era la misma que la de otra app de Manu. La nueva dirección se eligió entre tres propuestas (Rack, Taller y Pads) y se ajustó tras su revisión.
**Prototipo:** Figma, archivo «SimpleSample - Prototipo Sprint 2», página Pantallas (11 pantallas, 3 en oscuro, flujo con overlay del +).
**Alcance (confirmado por Manu el 3 de diciembre de 2026):** los carriles permiten cortar y mover clips dentro de cada pista (ver D-15). Calendario previsto de la grabadora, flexible entre sprints: teclado de referencia y afinador en el Sprint 3; piano roll con detección de notas y «Quitar» en el Sprint 4; «Ajustar a la nota» como línea futura.

## D-15. Cortar y mover clips dentro de cada pista
**Fecha:** 3 de diciembre de 2026 · modifica el alcance del anteproyecto
**Decisión:** en el editor, cada carril permite cortar y mover los clips de su pista. Sigue fuera del alcance la mezcla entre pistas, la automatización y la mezcla avanzada. Prioridad Could: si no cabe en el Sprint 3, pasa al Sprint 4 sin bloquear las funciones Must.
**Motivo:** un proyecto de una sola pista en el que no se puede cortar ni mover nada no sería útil. El anteproyecto dejaba fuera la «edición multipista en timeline»; el cambio admite la edición dentro de una pista y mantiene fuera lo que de verdad es multipista.
**Descartadas:** carriles solo para ver y escuchar (propuesta inicial del rediseño D-14) y edición multipista completa con mezcla entre pistas (demasiado coste y fuera de alcance).

## D-16. Librerías de seguridad de la API: PyJWT y pwdlib
**Fecha:** 3 de diciembre de 2026 · amplía D-12
**Decisión:** la API usa `PyJWT` para firmar y verificar los tokens JWT y `pwdlib[argon2]` para el hash de contraseñas (Argon2, con sal y lento a propósito).
**Motivo:** es lo que recomienda la documentación oficial de FastAPI en su tutorial de seguridad con OAuth2 y JWT (https://fastapi.tiangolo.com/tutorial/security/oauth2-jwt/). `passlib` ya no se usa. Ambas librerías son gratuitas, en línea con D-05.
**Descartadas:** `passlib` (ya no es lo que recomienda la documentación de FastAPI) y cifrar las contraseñas (se podrían descifrar con la clave, mientras que un hash no se puede deshacer).

## D-17. Arquitectura de la app según el arquetipo hexagonal de Acceso a Datos
**Fecha:** 4 de diciembre de 2026 · revisa D-08
**Decisión:** la app Flutter sigue la estructura del arquetipo hexagonal que el profesor usa en Acceso a Datos (rama `poc/hexagonal-archetype-example`), adaptada a Dart: `lib/domain/` (modelos, lógica, interfaces de casos de uso y puertos), `lib/application/` (implementaciones de los casos de uso), `lib/infrastructure/` (adaptadores `audio/`, `sqlite/` y `api/`, cada uno con su modelo y su mapper), `lib/presentation/` (pantallas y providers, que solo llaman a los casos de uso) y `lib/boot/` (arranque e inyección de adaptadores). Los repositorios se parten en un puerto por operación (`ProyectoRead`, `ProyectoCreate`, `ProyectoUpdate`, `ProyectoDelete`…).
**Motivo:** es el patrón de referencia del tutor y el que se usa en empresa. Además, encaja con SimpleSample: leer un proyecto lo cumple SQLite aunque no haya conexión y guardarlo, SQLite y la API, así que separar los puertos de lectura y escritura tiene un uso real. Los mappers evitan que un cambio en el JSON o en las tablas llegue al dominio. Se decide antes de escribir la primera línea de Flutter, así que el coste en código es cero.
**Descartada:** la versión «pragmática» de la memoria v2.0 previa (sin capa de casos de uso y un puerto por recurso), que tenía menos código de enlace pero se alejaba del arquetipo.
**Pendiente:** la API sigue siendo por capas (routers, servicios, repositorios), como el ejemplo por capas del mismo repositorio.
