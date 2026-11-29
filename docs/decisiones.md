# Registro de decisiones técnicas

Cada decisión importante se apunta aquí con su fecha, qué se decidió, por qué y qué alternativas se descartaron. Sirve para que ninguna conversación con la IA la contradiga y como material directo para la memoria.

## D-01. Flutter como framework
**Fecha:** septiembre 2026
**Decisión:** desarrollar con Flutter y Dart.
**Motivo:** un único código para Windows, Android e iOS, encaja con el ciclo de DAM, rendimiento nativo y curva de aprendizaje asumible.
**Descartadas:** aplicación web con Electron (peor latencia de audio) y C++ con JUCE (curva de aprendizaje excesiva para un curso).

## D-02. Plataformas
**Fecha:** septiembre 2026
**Decisión:** Windows y Android como plataformas garantizadas; iOS como objetivo opcional.
**Motivo:** compilar para iOS requiere macOS (se usaría GitHub Actions) y sin cuenta de pago la app caduca a los 7 días en el iPhone.

## D-03. Backend (cerrada)
**Fecha original:** septiembre 2026 · **Revisiones:** octubre 2026 (Supabase pasa a pendiente) y noviembre 2026 (Sprint 2, se cierra)
**Decisión:** Python + FastAPI como framework de la API REST, PostgreSQL como SGBD, desplegado en Railway (plan gratuito).
**Motivo:** el profesor indicó en el kick-off que no era conveniente usar Supabase sin entender la arquitectura por capas, ya que mezclaba responsabilidades. Construir la API propia obliga a diseñar el modelo relacional, los endpoints y la autenticación de forma explícita, lo que es más didáctico para DAM y demostrable ante el tribunal. Python se elige porque ya se trabaja en el ciclo, lo que reduce la curva de aprendizaje. FastAPI genera documentación OpenAPI automática (Swagger UI), que cubre directamente el entregable CE.h del Sprint 2. Railway ofrece despliegue gratuito sin gestión de servidores.
**Descartadas:** Supabase (mezcla capas, el profesor lo desaconsejó), Firebase (exige plan de pago para Storage), Node.js + Express (Python ya se conoce del ciclo y FastAPI aporta más valor en la demo).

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
**Fecha original:** noviembre 2026 · **Revisión:** 29 de noviembre de 2026 (Sprint 2), a propuesta del profesor y tras comparar alternativas
**Decisión:** arquitectura hexagonal pragmática (puertos y adaptadores) en la app Flutter, y arquitectura por capas simple (routers, servicios y repositorios) en la API FastAPI. Son dos proyectos distintos y se documentan con diagramas separados.

Estructura de la app, dentro de `lib/`:
- `domain/`: modelos, lógica pura (secuenciador, cuantización, recorte automático) y los **puertos**, que son interfaces abstractas con lo que el dominio necesita del exterior (reproducir y grabar audio, guardar y cargar samples y proyectos, autenticación, foro). No importa ningún paquete externo.
- `audio/`: adaptador que implementa los puertos de audio con flutter_soloud y record.
- `data/`: adaptadores que implementan los puertos de persistencia: cliente HTTP de la API REST y SQLite local.
- `presentation/`: pantallas, widgets y providers de Riverpod. Es quien conduce al dominio. Los providers hacen de punto de montaje: deciden qué adaptador concreto se inyecta en cada puerto.

**Regla de dependencias:** todo apunta hacia el dominio. `presentation/`, `audio/` y `data/` pueden importar `domain/`; `domain/` no importa a ninguno de ellos.
**Motivo:** SimpleSample tiene lógica propia (secuenciador, cuantización, recorte) que depende de un motor de audio externo. Aislar el dominio permite probar esa lógica sin cargar flutter_soloud, sustituir una librería cambiando solo un adaptador y explicar en la defensa por qué cada fichero está donde está. Es además una evolución pequeña de la versión anterior, ya que `audio/` y `data/` ya estaban separados; lo nuevo son las interfaces en el dominio. En la versión anterior se planteaba que el audio encajaría como un servicio de la capa de datos; ahora pasa a ser un adaptador propio.
**Pragmática significa:** sin capa independiente de casos de uso. La lógica de aplicación vive en servicios del dominio y se crean puertos solo para lo que de verdad es externo. Tampoco hay carpeta core/: lo común vive en domain/ o en el adaptador correspondiente.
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
