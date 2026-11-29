# Revisión para App Store — 29/11/2026

Alcance: app de estudiante, rama `aplicacion-sin-google`, versión 1.0.0+2 y sus
servicios. Fuente y servicios comprobables preparados; quedan el archivo firmado,
pruebas en dispositivos Apple y los campos de App Store Connect. La revisión
desde Linux no certifica el binario iOS ni sustituye la decisión de App Review.

## Resultado

| Área | Evidencia y estado |
| --- | --- |
| Funcionalidad | Intranet, perfil, QR real, historial y avisos revisados. No se inicia la simulación Linux. |
| Acceso de revisión | El responsable confirmó cuenta real disponible y autorización UPT; no se verificaron documentos ni se usaron esas credenciales. |
| Inicio de sesión | Solo cuenta educativa existente; encaja en la excepción educativa de 4.8. Google no está en el flujo activo. |
| Privacidad y soporte | Enlaces accesibles antes/después del login; política, contacto y soporte HTTPS publicados. |
| Aviso de datos | Se aclaró consulta de nombre, código y escuela y creación de la identidad después de verificar. |
| Eliminación | Revocación inmediata y borrado transaccional de base operativa a los 30 días. Cola SQL persistente; no se conserva bloqueo posterior. |
| Comprobante | Fecha en hora de Lima, PROGRAMADA distinta de COMPLETADA. Sin identidad tras el borrado; caduca un día después de la fecha prevista. |
| Permisos | Flujo activo sin GPS; biometría opcional. Sin cámara, micrófono, contactos ni ubicación en segundo plano. Descripción de ubicación conservada solo por compatibilidad del módulo heredado. |
| Seguridad | HTTPS/ATS, Keychain privado sin iCloud, limpieza al cerrar sesión y revocación servidor revisados. |
| Compras y tracking | Sin anuncios, IDFA, tracking publicitario, compras, suscripciones ni contenido público generado por usuarios. |
| Configuración iOS | Bundle ID propio, mínimo iOS 13, iconos sin alfa, permisos y entitlements: fuente validada. |
| SDK | Manifiestos fuente disponibles. El filtro de archivo exige Flutter y SDK listados presentes en el lockfile. Archivo real y firmas pendientes. |
| Diseño y accesibilidad | Pruebas de texto grande y pantallas pequeñas aprobadas; falta iPhone/iPad, orientación y VoiceOver reales. El CAPTCHA es visual. |
| Proveedor | Retención de respaldos/logs y restauración que respete borrados: configuración externa pendiente de acreditar. |

Reglas contrastadas con las [guías de App Review](https://developer.apple.com/app-store/review/guidelines/) y los [requisitos de SDK](https://developer.apple.com/support/third-party-SDK-requirements/).

## Evidencia de pruebas

- Flutter: análisis sin incidencias y 195 pruebas con `config/app_store.json`.
- Validador de publicación: fuente/configuración correctas y 7 pruebas que rechazan metadatos o manifiestos incompletos/incorrectos.
- API: 167 pruebas en MySQL 8.4 aislado. Migración 018, revocación, fecha fija, repetición concurrente, vencimiento, rollback y recuperación de cola.
- Portal: 6 pruebas de formulario, CSRF, cookie, fecha, comprobante y errores.
- Servicios publicados: salud API 200; privacidad, soporte y eliminación 200; CAPTCHA real PNG 200; identidad sin sesión 401. Cliente Dart con TLS normal, sin credenciales personales.

Los vencimientos se adelantaron solo en datos ficticios del MySQL aislado. No se
elimina ninguna cuenta real como parte de esta auditoría. Disponer de una cuenta
de intranet no equivale a haber probado el binario iOS con ella.

## Plazo de borrado y búsqueda normativa

El responsable eligió borrado completo en 30 días y revocación al confirmar.
Es una decisión operativa: el flujo nuevo no invoca una excepción de conservación
de bloqueos después del borrado. Apple admite un plazo razonable de tramitación
informando duración y finalización; no garantiza por sí solo la aprobación de
cualquier plazo de 30 días.
[Guía de eliminación](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/).

Se revisó el [aviso oficial de la UPT](https://portal.upt.edu.pe/site/web/contenido/notificaciones-general/tratamiento-de-datos-personales): conservación según finalidad y normativa, con derecho de cancelación; no fija 30 días para nuestro bloqueo. Los artículos 82–85 del reglamento peruano contemplan supresión y excepciones que necesitan justificación en su contexto. No se encontró una obligación pública específica de conservar esta referencia durante 30 días tras borrar la cuenta. El bloqueo de datos durante una solicitud de supresión es distinto de una restricción de ingreso al campus.
[Normativa oficial: Ley 29733 y D.S. 016-2024-JUS](https://diariooficial.elperuano.pe/Normas/obtenerDocumento?idNorma=23).

## Pendientes para enviar

1. En Mac: Xcode 26+, SDK iOS 26+, equipo de firma y Bundle ID autorizado. Ejecutar `bash scripts/compilar_app_store.sh config/app_store.json`. Validar en Xcode Organizer y revisar el informe de privacidad. El filtro comprueba plataforma, versiones, Bundle ID y manifiestos, pero no certifica firmas ni todos los motivos de API aprobados. [Requisitos vigentes](https://developer.apple.com/news/upcoming-requirements/).
2. En iPhone/iPad y TestFlight: instalación nueva, intranet real, CAPTCHA incorrecto, renovación, QR en línea/offline, biometría opcional y cierre. Con una cuenta desechable, confirmar eliminación y comprobar revocación, fecha y consulta de estado. El borrado definitivo se ejecuta al vencer; no adelantar una cuenta real para simularlo.
3. En App Store Connect: credenciales privadas de revisión, contacto, notas, política, soporte, edad, capturas reales iOS, territorios y derechos. Completar cifrado considerando TLS/Keychain y HMAC de autenticación; no se declaró una exención sin evaluarla. Si se distribuye en UE, completar el estado de comerciante aplicable.
4. Completar [privacidad](PRIVACIDAD_PARA_PUBLICAR.md) según los datos efectivamente tratados y el informe de Xcode. Confirmar ciclo de respaldos/logs y restauraciones con el proveedor; el manifiesto no rellena el cuestionario de Apple.

Si `+2` ya se usó en App Store Connect, incrementar el número antes de construir
el siguiente archivo. No usar capturas Linux ni datos personales como material
de publicación.
