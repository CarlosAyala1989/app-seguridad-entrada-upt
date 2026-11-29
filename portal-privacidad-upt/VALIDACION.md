# Validación de aplicacion-sin-google

Comprobaciones del 27 y 28/11/2026, exclusivamente en esta rama.

| Comprobación | Resultado |
| --- | --- |
| API completa en MySQL 8.4 aislado | 161 pruebas aprobadas, sin omisiones. |
| App de estudiante | 195 pruebas aprobadas; análisis Flutter sin incidencias. |
| Portal | 6 pruebas aprobadas y sintaxis correcta. |
| API integrada en el repositorio de app | 7 pruebas específicas de intranet/QR global/eliminación aprobadas. |
| Análisis estático de API integrada | 110 archivos JavaScript comprobados. |
| Fuente y configuración de App Store | Verificación local correcta. |
| Dockerfile de API y portal | Ambas imágenes construidas. |
| Arranque de ambos contenedores | Saludables; healthchecks HTTP 200. |
| Portal sin Environment adicional | Dockerfile con dominios públicos predeterminados; saludable y `/salud`, `/privacidad`, `/soporte` HTTP 200. |
| API de la imagen | Autenticación INTRANET, geocerca desactivada, rutas Google HTTP 404. |
| Intranet real desde la imagen API | CAPTCHA PNG obtenido, HTTP 200. |
| Portal desde la imagen | Privacidad, soporte y eliminación HTTP 200; formulario y CAPTCHA visibles en HTML, sin Google. |
| Base remota respaldoseguridad | 17 migraciones, 5 roles, 8 configuraciones, administrador inicial y agrupador GLOBAL. |

Las pruebas de datos utilizan una base MySQL local separada con identidades
ficticias. Cubren consumo de verificaciones, CAPTCHA fallido y reutilizado,
registro sin correo inventado, sesión, QR sin GPS, lectura sin coordenadas,
uso único, cuentas deshabilitadas, eliminación con confirmación, revocación,
reintentos, cuentas recreadas, roles compartidos y restricción institucional
seudonimizada. El código de Google y geocerca anterior permanece probado fuera
del flujo activo de esta rama.

La base remota indicada por el responsable estaba vacía. Se preparó con sus
migraciones, catálogos, cuenta administrativa y acceso lógico GLOBAL. No se
copiaron estudiantes ni credenciales académicas de la versión main. Las claves
y datos de conexión están en el archivo local ignorado `.env.aplicacion-sin-google`.

La imagen API se construyó localmente con `docker build --network=host` después
de un error de conectividad al registro npm en la red de build predeterminada.
Ambas imágenes se ejecutaron y comprobaron en una red Docker privada normal.
Los Dockerfile no contienen secretos ni dependen de ese parámetro de build.

La prueba real de intranet obtuvo el CAPTCHA; no se introdujeron credenciales
académicas ni se eliminó una cuenta de la base remota. Antes de enviar a Apple,
completar acceso y eliminación con una cuenta real desechable, probar en Safari,
iPhone/iPad y TestFlight, y completar firma/metadatos. Los dominios nuevos deben
configurarse en aplicaciones Dokploy independientes que desplieguen esta rama.
La retención de respaldos y logs externos se configura en el proveedor.

## Actualización 29/11/2026

- API: 167 pruebas en MySQL 8.4 aislado; migración 018 y cola persistente.
- App: 195 pruebas con configuración App Store y análisis sin incidencias.
- Portal: 6 pruebas con estado PROGRAMADA, fecha y comprobante de hasta 31 días.
- Filtro del archivo iOS: 7 pruebas de metadatos/manifiestos; archivo firmado pendiente.
- La fecha de borrado se adelanta solo en datos ficticios, nunca en producción.

La confirmación ahora revoca acceso y programa el borrado a 30 días. La evidencia
histórica de arriba corresponde al comportamiento anterior de borrado inmediato.
