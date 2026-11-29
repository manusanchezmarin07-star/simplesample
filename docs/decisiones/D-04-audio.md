# D-04. Audio
**Fecha:** septiembre 2026
**Decisión:** flutter_soloud para reproducción y efectos, record para la grabación.
**Motivo:** baja latencia, control de la velocidad de reproducción (base del modo teclado) y filtros incluidos.
**Pendiente de validar:** latencia real en Android. La prueba de concepto del Sprint 1 solo ejecutó la app base de Flutter en Windows; la integración de estos paquetes se valida al empezar el desarrollo del audio.
**Dato comprobado (pub.dev, octubre 2026):** record exige Android API 23 como mínimo; flutter_soloud, API 21. Por eso el mínimo del proyecto es Android 6.0 (API 23).

Relacionada: [[D-01-flutter]], [[D-08-arquitectura]]
