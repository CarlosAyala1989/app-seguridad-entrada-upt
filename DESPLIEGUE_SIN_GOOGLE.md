# Despliegue independiente: aplicacion-sin-google

La rama existe en los dos repositorios. Main y los dominios anteriores conservan
su versión con Google. Esta variante usa solo intranet y CAPTCHA para acceso y
eliminación, y no comprueba ubicación GPS ni geocercas.

## Aplicaciones Dokploy

Crear dos Applications independientes, con HTTPS y puerto del dominio 3000:

| Campo | API | Portal |
| --- | --- | --- |
| Repositorio | CarlosAyala1989/proyecto-moviles-entrada-upt | CarlosAyala1989/app-seguridad-entrada-upt |
| Branch | aplicacion-sin-google | aplicacion-sin-google |
| Build Path | /api-backend-entrada-upt | /portal-privacidad-upt |
| Build Type | Dockerfile | Dockerfile |
| Docker File | Dockerfile | Dockerfile |
| Dominio | api-sin-google.fottuto.men | ingresoupt-estudiante.fottuto.men |
| Healthcheck | /api/salud | /salud |

Desplegar primero la API y después el portal. Ambos Dockerfile están incluidos
y comprobados. La API instala Chromium y Tesseract y prepara el esquema al
arrancar. Usar una réplica para que las sesiones de CAPTCHA no salten entre
procesos. Las aplicaciones de main pueden seguir desplegando su propia rama.

## Variables

Para la API, copiar el contenido del archivo **local**
`api-backend-entrada-upt/.env.aplicacion-sin-google` a Environment de su nueva
Application. Se preparó en ambas carpetas de API y está excluido de Git y Docker.
Incluye la base exclusiva `respaldoseguridad`, claves persistentes nuevas y los
datos del administrador inicial. Conservar las mismas claves entre despliegues.
El administrador es de la API; no es una cuenta académica de intranet.

El portal incluye los dominios de esta variante en su Dockerfile y puede
arrancar sin variables adicionales. Para sobrescribirlos, copiar
`portal-privacidad-upt/.env.example` a Environment:

```dotenv
NODE_ENV=production
PORT=3000
SITIO_PUBLICO_URL=https://ingresoupt-estudiante.fottuto.men
API_BASE_URL=https://api-sin-google.fottuto.men/api
RESPONSABLE_NOMBRE=Carlos Daniel Ayala Ramos
SOPORTE_CORREO=ca2022074266@virtual.upt.pe
ALOJAMIENTO_DESCRIPCION=Infraestructura administrada por el responsable del servicio mediante Dokploy.
```

No se necesitan variables OAuth ni callbacks Google en esta variante. El portal
no recibe claves de servidor ni credenciales de base de datos.

## Base y comportamiento

El arranque de esta versión aplica 18 migraciones, 5 roles, 8 configuraciones, un
administrador inicial y el agrupador GLOBAL. No contiene estudiantes de ejemplo:
se crean después de autenticar correctamente con la intranet real. El arranque
es idempotente y conserva el administrador existente. Producción rechaza una
base distinta de `respaldoseguridad` para evitar tocar la de main.

GLOBAL agrupa registros y asignaciones; no representa una posición del usuario.
El QR no guarda coordenadas, puede generarse desde cualquier lugar y mantiene
identidad, autorización, sesión, caducidad, rotación y uso único. Para leer los QR
de esta versión el verificador debe usar esta API, ya que su base es independiente.
La aplicación de seguridad no se modificó.

## App Store

La app de estudiante ya usa los dominios nuevos en `config/app_store.json` y como
valores predeterminados. Versión 1.0.0+2; política y aviso 1.4. Conserva privacidad,
soporte, borrado con intranet y confirmación, almacenamiento seguro y retención
acordada. Ver [publicación iOS](aplicacion_estudiante/docs/app_store/PUBLICACION.md).

Para App Review se entrega el código y contraseña de una cuenta real de intranet
habilitada por la institución. El CAPTCHA permanece. La cuenta administrativa
de la base no sustituye esas credenciales académicas. Completar el acceso y
borrado reales, firma, TestFlight y metadatos antes del envío. Mantener en el
proveedor el máximo de 30 días para respaldos y logs.

Resultados de comprobación: [validación](portal-privacidad-upt/VALIDACION.md).

## Actualización de borrado a 30 días — 29/11/2026

La migración 018 crea una cola SQL persistente. Confirmar revoca el acceso y
programa el borrado completo de la base operativa para 30 días después. La tarea
se ejecuta al arrancar y cada minuto. No se retiene un bloqueo después del borrado.
El portal conserva un comprobante hasta un día después de la fecha prevista.
No hay nuevas variables de entorno. API y portal conservan sus Dockerfiles.
Desplegar primero la API y comprobar `eliminacion_cuenta_plazo_dias: 30` en `/api`;
después desplegar el portal. Ver la [auditoría Apple](aplicacion_estudiante/docs/app_store/AUDITORIA_APP_STORE.md).
