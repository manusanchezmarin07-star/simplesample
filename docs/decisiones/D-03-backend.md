# D-03. Backend (cerrada)
**Fecha original:** septiembre 2026 · **Revisiones:** octubre 2026 (Supabase pasa a pendiente) y noviembre 2026 (Sprint 2, se cierra)
**Decisión:** Python + FastAPI como framework de la API REST, PostgreSQL como SGBD, desplegado en Railway (plan gratuito).
**Motivo:** el profesor indicó en el kick-off que no era conveniente usar Supabase sin entender la arquitectura por capas, ya que mezclaba responsabilidades. Construir la API propia obliga a diseñar el modelo relacional, los endpoints y la autenticación de forma explícita, lo que es más didáctico para DAM y demostrable ante el tribunal. Python se elige porque ya se trabaja en el ciclo, lo que reduce la curva de aprendizaje. FastAPI genera documentación OpenAPI automática (Swagger UI), que cubre directamente el entregable CE.h del Sprint 2. Railway ofrece despliegue gratuito sin gestión de servidores.
**Descartadas:** Supabase (mezcla capas, el profesor lo desaconsejó), Firebase (exige plan de pago para Storage), Node.js + Express (Python ya se conoce del ciclo y FastAPI aporta más valor en la demo).

Relacionada: [[D-08-arquitectura]], [[D-05-presupuesto-cero]]
