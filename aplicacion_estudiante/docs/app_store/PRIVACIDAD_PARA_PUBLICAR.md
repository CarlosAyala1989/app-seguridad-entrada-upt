# Privacidad de la variante intranet

Aviso y política 1.4, 29/11/2026. Responsable: Carlos Daniel Ayala Ramos.
Contacto: ca2022074266@virtual.upt.pe.
Política pública: https://ingresoupt-estudiante.fottuto.men/privacidad.

La contraseña de intranet solo se usa durante la comprobación y no se almacena.
No se consulta GPS ni se obtiene ubicación; no se usa Google para autenticar.

| Datos del servicio | Tipo del manifiesto | Finalidad |
| --- | --- | --- |
| Nombre y apellidos | Name | Identidad institucional |
| Código y cuenta | UserID | Acceso, perfil y autorización |
| Identificador aleatorio de instalación | DeviceID | Vinculación y seguridad del QR |
| Escuela, estados, historial, avisos y metadatos de seguridad | OtherDataTypes | Identidad y control de acceso |
| Correo, si se incorpora al perfil | EmailAddress | Perfil; no se inventan correos |
| Fotografía, si existe en el perfil | PhotosorVideos | Credencial; no se accede a la fototeca |

Datos vinculados a la cuenta, para funcionalidad, sin tracking. Contrastar el
tratamiento real y el informe de Xcode antes de completar App Store Connect:
los campos opcionales no prueban por sí solos recopilación. La app solo recibe
el resultado de la biometría del sistema; no recoge plantillas biométricas.
No declarar «Datos no recopilados»: el servicio guarda identidad e historial.
[Definiciones de Apple](https://developer.apple.com/app-store/app-privacy-details/).

La verificación previa caduca en 10 minutos. Confirmar ELIMINAR revoca acceso,
sesiones, dispositivos y QR; deja la cuenta inactiva y programa su borrado
transaccional de la base operativa para 30 días después. Repetir la solicitud no
prorroga la fecha. No queda una referencia HMAC de bloqueo tras el borrado del
flujo activo. El comprobante queda sin identidad y caduca un día después de la
fecha prevista. La matrícula y la cuenta académica externa no se eliminan.

Registros de acceso, avisos, intentos y auditorías de estudiantes: depuración al
superar 30 días. Respaldos y logs externos: máximo 30 días. Restaurar también la
cola y ejecutar los borrados vencidos antes de habilitar acceso; nunca reactivar
una cuenta eliminada. Confirmar esta configuración con Dokploy/proveedor.

Los 30 días fueron elegidos por el responsable, no impuestos por una norma de la
UPT. Apple admite un tiempo razonable de tramitación con plazo y confirmación;
no garantiza que todo plazo de 30 días esté aprobado de antemano.
[Guía de eliminación](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/).
