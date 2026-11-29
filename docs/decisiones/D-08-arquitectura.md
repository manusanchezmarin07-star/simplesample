# D-08. Arquitectura (revisada)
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

Relacionada: [[D-03-backend]], [[D-04-audio]], [[D-10-herramienta-diagramas]]
