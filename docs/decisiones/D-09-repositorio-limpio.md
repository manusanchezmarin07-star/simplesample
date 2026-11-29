# D-09. Repositorio limpio
**Fecha:** noviembre 2026
**Decisión:** fuera del repositorio todo lo que es configuración local de cada equipo (`.idea/`, `*.iml`) y el servidor MCP de Supabase, que ya no se usa. El `.gitignore` pasa a ser el de una app Flutter en lugar del genérico de Dart.
**Motivo:** el repositorio es público y lo revisa el profesor; solo debe contener lo que hace falta para compilar, documentar y trabajar en el proyecto.

Relacionada: [[D-06-ramas]]
