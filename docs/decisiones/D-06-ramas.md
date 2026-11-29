# D-06. Estrategia de ramas (revisada)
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

Relacionada: [[D-09-repositorio-limpio]]
