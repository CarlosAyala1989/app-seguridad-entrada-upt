# Publicación de la variante solo intranet

Rama `aplicacion-sin-google`, versión 1.0.0+2. Esta variante usa únicamente la
intranet UPT para registro y acceso. Conserva el código Google fuera del flujo
activo y no abre su navegador ni monta sus rutas en la API de producción.

## Dominios y despliegue

- API: `https://api-sin-google.fottuto.men/api`.
- Privacidad: `https://ingresoupt-estudiante.fottuto.men/privacidad`.
- Soporte: `https://ingresoupt-estudiante.fottuto.men/soporte`.
- Eliminación: `https://ingresoupt-estudiante.fottuto.men/eliminar-cuenta`.

Los valores están en `config/app_store.json` y como valores predeterminados.
La API se despliega desde `CarlosAyala1989/proyecto-moviles-entrada-upt`, rama
`aplicacion-sin-google`, Build Path `/api-backend-entrada-upt`, Dockerfile
`Dockerfile`, puerto 3000. El portal se despliega desde este repositorio y rama,
Build Path `/portal-privacidad-upt`, Dockerfile `Dockerfile`, puerto 3000.
Crear aplicaciones independientes de main y usar exclusivamente la base
`respaldoseguridad`. Ver la [guía de API](../../../api-backend-entrada-upt/docs/variante_sin_google.md).

## Comportamiento y privacidad

El usuario introduce código, contraseña de intranet y CAPTCHA. La contraseña
no se guarda. La sesión se guarda en Keychain privado, sin iCloud ni migración.
La intranet proporciona código, nombre y escuela. El correo y fotografía son
opcionales; no se inventa un correo para crear la identidad.

Esta rama no aplica geocercas ni solicita el permiso de GPS. No obtiene ni
transmite coordenadas del teléfono. El QR sigue exigiendo identidad verificada,
cuenta activa, autorización, sesión válida, caducidad, rotación y uso único.
El código heredado de ubicación permanece fuera del flujo activo. La descripción
When In Use se conserva por compatibilidad con ese módulo, que no se invoca.
El manifiesto de esta variante no declara recopilación de ubicación precisa.

El aviso 1.3 y las páginas públicas explican intranet, ausencia de GPS, responsable,
retención de 30 días y eliminación. Cuenta y ayuda está disponible antes y después
del acceso; enlaza directamente a la eliminación. La web vuelve a verificar la
intranet y exige confirmación ELIMINAR. El borrado es transaccional y revoca
sesiones, dispositivos y QR. Una restricción institucional se mantiene separada,
seudonimizada, durante como máximo 30 días, por indicación del responsable.

Se mantienen ATS/HTTPS, bloqueo biométrico opcional, limpieza al cerrar sesión,
permisos mínimos y manifiestos de privacidad. La política de respaldos y logs
externos se configura en Dokploy/proveedor con máximo de 30 días.

## Compilar y enviar

En Linux se comprueba el código y la configuración:

```bash
python3 scripts/verificar_app_store.py
flutter analyze
flutter test --dart-define-from-file=config/app_store.json
```

En Mac, configurar el equipo de firma y el Bundle ID autorizado
`pe.edu.upt.identidad.estudiante`. Compilar con Xcode 26 o posterior y SDK iOS 26
o posterior, validar el archivo y comprobar los manifiestos de los SDK incluidos:

```bash
bash scripts/compilar_app_store.sh config/app_store.json
```

La compilación local no publica la app. Probar el binario firmado en iPhone,
iPad y TestFlight: instalación nueva, CAPTCHA, credenciales incorrectas, entrada,
renovación y cierre de sesión, QR global sin pedir GPS, biometría y eliminación
completa de una cuenta desechable.

App Store Connect requiere usuario y contraseña de una cuenta real de intranet
habilitada por la institución; crear una cuenta en la base local no crea esas
credenciales académicas. Completar las [notas de revisión](NOTAS_APP_REVIEW.md)
y comprobar el acceso desde un dispositivo nuevo. No existe un bypass de la
intranet ni un modo oculto para revisores.

Completar capturas reales sin datos personales, categoría, clasificación de edad,
derechos de uso de la marca, contacto y cuestionario de cifrado. Declarar los datos
según el servicio real y el informe del archivo: nombre, identificadores de usuario
y dispositivo, otros datos de identidad e ingresos; correo/foto solo si realmente
se tratan. Sin tracking publicitario ni ubicación. El manifiesto no completa el
formulario de privacidad por sí mismo. No declarar accesibilidad sin comprobarla;
el CAPTCHA institucional actual requiere visión.

Todavía hace falta el despliegue de esta rama, una prueba completa con intranet
real y la validación iOS/firma/metadatos. Estas comprobaciones no garantizan la
aprobación de App Review. [Requisitos de eliminación](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion).
