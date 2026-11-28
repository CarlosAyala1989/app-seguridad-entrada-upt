# Notas de revisión: variante intranet

Completar las credenciales únicamente en App Store Connect; no guardarlas en Git.

Identidad UPT Estudiante muestra la identidad institucional, permite presentar
un QR temporal, consultar historial y recibir avisos de acceso. Esta versión
requiere solamente una cuenta académica de intranet UPT existente. No utiliza
Google para registro, acceso ni eliminación. No hay compras, anuncios ni tracking.

## Acceso de prueba

- Usuario: [CÓDIGO DE UNA CUENTA REAL DE INTRANET HABILITADA PARA REVISIÓN].
- Contraseña: [COMPLETAR EN APP STORE CONNECT].
- CAPTCHA: introducir los números que muestra el formulario y pulsar Verificar.
- Contacto: Carlos Daniel Ayala Ramos, ca2022074266@virtual.upt.pe.

La cuenta de revisión debe poder autenticarse desde un dispositivo nuevo. No se
crea una cuenta académica al registrar una identidad en la base de esta app.
La API no incluye una contraseña maestra ni un bypass de la intranet.

## QR y permisos

El revisor puede generar el QR desde cualquier ubicación: esta versión no aplica
geocerca ni consulta GPS. La identidad, cuenta activa, autorización, sesión,
vigencia y uso único continúan verificándose. Si se necesita probar la lectura,
adjuntar los pasos y recursos del verificador autorizado [COMPLETAR].
Face ID/Touch ID es opcional; la app solo recibe el resultado del sistema.

## Privacidad y eliminación

La política y soporte son accesibles antes y después de iniciar sesión:
https://ingresoupt-estudiante.fottuto.men/privacidad
https://ingresoupt-estudiante.fottuto.men/soporte

Cuenta y ayuda → Eliminar mi cuenta abre directamente:
https://ingresoupt-estudiante.fottuto.men/eliminar-cuenta

La persona verifica código, contraseña y CAPTCHA de intranet, revisa su cuenta
y confirma ELIMINAR. Se elimina la cuenta y sus datos asociados de la base
operativa; no se elimina la matrícula ni la cuenta académica externa. Retención
máxima de registros y respaldos: 30 días. Una restricción institucional se
conserva separada y seudonimizada por como máximo ese plazo, según la política.

Antes del envío: completar una prueba real de acceso y de eliminación con una
cuenta desechable, verificar los respaldos y probar el binario en dispositivos Apple.
