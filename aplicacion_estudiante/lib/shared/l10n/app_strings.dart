final class AppStrings {
  const AppStrings._();

  static const appTitle = 'Ingreso UPT';
  static const profileTitle = 'Identidad digital UPT';
  static const loadingProfile = 'Cargando perfil digital';
  static const preparingSession = 'Preparando una sesión segura…';
  static const universityName = 'Universidad Privada de Tacna';
  static const welcomeBadge = 'Control de ingreso al campus';
  static const welcomeTitle = 'Identidad Digital UPT';
  static const welcomeBody =
      'Tu carné universitario y tu código QR de ingreso al campus, '
      'en un solo lugar.';
  static const welcomeLogin = 'Iniciar sesión';
  static const welcomePrivacy = 'Aviso de privacidad';
  static const welcomeFooter =
      'Acceso exclusivo para la comunidad universitaria de la UPT';
  static const welcomeCampus = 'Campus Capanique · Tacna';
  static const cardSubtitle = 'Carné universitario digital';
  static const identityVerified = 'Identidad verificada por la UPT';
  static const canEnterDetail =
      'Identidad verificada, cuenta activa y acceso autorizado.';
  static const loginTitle = 'Verifica tu identidad';
  static const loginSubtitle = 'Credenciales de la intranet académica';
  static const loginStep1 = 'Credenciales UPT';
  static const loginCodeLabel = 'Código universitario';
  static const loginPasswordLabel = 'Contraseña de la intranet';
  static const loginCaptchaTitle = 'Control de seguridad';
  static const loginVerify = 'Verificar';
  static const loginFooter =
      'Tus credenciales se validan directamente con la intranet de la UPT';
  static const loginStep2Title = 'Autenticación en dos pasos';
  static const loginStep2Subtitle = 'Cuenta institucional @virtual.upt.pe';
  static const loginStep2 = 'Correo institucional';
  static const loginIntranetVerified = 'Identidad de intranet verificada';
  static const loginFullName = 'Nombre completo';
  static const loginInstitutionalCode = 'Código institucional';
  static const loginSchool = 'Escuela profesional';
  static const loginNotInIntranet = 'No disponible en la intranet';
  static const loginContinueGoogle = 'Continuar con Google institucional';
  static const loginDeviceNotice =
      'Por seguridad, no inicies sesión en dispositivos compartidos o de '
      'uso público.';
  static const loginBackToStep1 = 'Regresar al paso anterior';
  static const logout = 'Cerrar sesión';
  static const logoutConfirmTitle = '¿Cerrar sesión?';
  static const logoutConfirmBody =
      'Para volver a ver tu identidad digital tendrás que iniciar sesión otra vez.';
  static const cancel = 'Cancelar';
  static const emptyProfile =
      'La identidad digital todavía no está disponible.';
  static const emptyProfileHelp =
      'Verifique su registro institucional o comuníquese con soporte.';
  static const reload = 'Volver a consultar';
  static const retry = 'Reintentar';
  static const code = 'Código';
  static const email = 'Correo';
  static const role = 'Rol';
  static const school = 'Escuela';
  static const identity = 'Identidad';
  static const access = 'Acceso';
  static const networkError =
      'No se pudo conectar con el servicio. Verifique su conexión.';
  static const timeoutError = 'El servicio tardó demasiado en responder.';
  static const unauthorizedError =
      'La sesión no es válida. Se requiere una nueva autenticación.';
  static const serverError = 'El servicio no está disponible temporalmente.';
  static const dataError =
      'La respuesta recibida no tiene el formato esperado.';
  static const unexpectedError =
      'Ocurrió un error inesperado. Inténtelo nuevamente.';
  static const locationWhyTitle = 'Usaremos tu ubicación';
  static const locationWhyBody =
      'Al generar tu código QR enviamos tu ubicación actual para comprobar '
      'que estás en una zona permitida del campus. El servicio de identidad '
      'registra las coordenadas junto al código emitido. Se consulta mientras '
      'esta pantalla está abierta y activa; no se incluye en el QR. '
      'Puedes negar el permiso y seguir consultando tu identidad e historial.';
  static const notNow = 'Ahora no';
  static const continueLabel = 'Continuar';
  static const qrTitle = 'Mi código QR';
  static const showQr = 'Mostrar mi código QR';
  static const qrIntro =
      'Genera un código QR temporal para presentarlo en la puerta. Se '
      'renueva solo mientras tengas esta pantalla abierta.';
  static const generateQr = 'Generar código QR';
  static const generatingQr = 'Generando tu código…';
  static const qrPassTitle = 'Pase de ingreso';
  static const qrPassSubtitle =
      'Acerca el código al lector del punto de acceso';
  static const qrErrorTitle = 'No se pudo generar';
  static const qrAccessPoint = 'Punto de acceso asignado';
  static const revokeQrHelp =
      'Úsalo solo si perdiste el celular o crees que alguien capturó tu '
      'código.';
  static const locationLawNote =
      'Tus datos se tratan conforme a la Ley N.° 29733, Ley de Protección '
      'de Datos Personales del Perú.';
  static const qrOfflineBadge = 'Sin conexión · generado en tu teléfono';
  static const qrOfflineOtp = 'Código';
  static const qrOfflineRenewPrefix = 'Cambia cada';
  static const qrOfflineRenewSuffix = 'segundos, sin usar internet ni GPS.';
  static const qrOfflineHelp =
      'El guardia lo valida con su conexión. Si cambiaste la hora del '
      'teléfono, conéctate para sincronizar.';
  static const qrOfflineNotLinked =
      'No hay conexión y este teléfono aún no está preparado para el QR sin '
      'conexión. Conéctate a internet y abre esta pantalla una vez.';
  static const showQrOffline = 'Mostrar mi QR sin conexión';
  static const qrValidUntil = 'Válido hasta las';
  static const qrAutoRenew = 'Se renueva automáticamente al vencer.';
  static const qrOneUse = 'Sirve una sola vez.';
  static const revokeQr = 'Anular código';
  static const revokeQrTitle = '¿Anular el código QR?';
  static const revokeQrBody =
      'El código dejará de servir en la puerta. Podrás generar otro cuando '
      'lo necesites.';
  static const qrRevoked = 'El código QR fue anulado.';
  static const qrGenerateError = 'No fue posible generar el código QR.';
  static const qrRevokeError = 'No fue posible anular el código QR.';
  static const qrClockError =
      'El código llegó vencido. Revisa que la fecha y hora del teléfono sean '
      'automáticas.';
  static const canEnter = 'Puedes ingresar al campus';
  static const cannotEnter = 'No puedes ingresar ahora';
  static const contactSupport =
      'Si crees que es un error, acude a la oficina de soporte.';
  static const qrNotAvailable =
      'Tu identidad aún no cumple los requisitos para solicitar un código QR.';
  static const timeLeft = 'Tiempo restante';
  static const secondsShort = 's';
  static const privacyTitle = 'Aviso de privacidad';
  static const privacyVersion = 'Versión';
  static const privacySince = 'vigente desde el';
  static const moreInfo = 'Más información';
  static const accountHelpTitle = 'Cuenta y ayuda';
  static const publicPrivacyPolicy = 'Política de privacidad en línea';
  static const supportTitle = 'Soporte y consultas sobre mis datos';
  static const institutionalAccountNotice =
      'El acceso requiere una cuenta de intranet académica de la UPT. '
      'La app registra tu identidad digital después de verificar tus credenciales.';
  static const loginDataNotice =
      'Al pulsar «Verificar», autorizas al servicio de identidad a '
      'validar tu código, contraseña y CAPTCHA con la intranet de la UPT y a '
      'consultar tu nombre, código y escuela para gestionar tu identidad digital. '
      'Si aún no tienes una cuenta en esta app, se creará después de verificarte. '
      'La contraseña solo se usa durante la comprobación y no se guarda. '
      'Puedes eliminar la cuenta desde «Cuenta y ayuda».';
  static const permissionSettings = 'Gestionar permisos del teléfono';
  static const permissionSettingsHelp =
      'La biometría es opcional y se configura desde tu identidad digital. '
      'Esta versión no solicita ubicación.';
  static const settingsOpenError =
      'Abre los ajustes de tu teléfono para gestionar los permisos de la app.';
  static const deleteAccount = 'Eliminar mi cuenta';
  static const deleteAccountHelp =
      'Borrado en 30 días, con revocación inmediata del acceso al confirmarlo.';
  static const deleteAccountExplanation =
      'Continuar abre la página de eliminación del servicio donde podrás confirmar '
      'el borrado completo de tu cuenta y sus datos dentro de 30 días. '
      'Al confirmar se revocan inmediatamente el acceso, las sesiones, los '
      'dispositivos y los códigos QR. El portal muestra la fecha programada y '
      'permite consultar cuándo se completa el proceso.\n\n'
      'Cerrar sesión o desinstalar la app solo retira el acceso desde este '
      'teléfono; no elimina la cuenta del servicio.';
  static const pageUnavailable =
      'No se pudo abrir el enlace. Vuelve a intentarlo o contacta con soporte.';
  static const pageOpenError =
      'No se pudo abrir la página. Verifica tu conexión e inténtalo otra vez.';
  static const historyTitle = 'Mi historial de ingresos';
  static const historyAll = 'Todos';
  static const historyEntries = 'Ingresos';
  static const historyRejections = 'Rechazos';
  static const historyEmpty =
      'Todavía no hay ingresos ni rechazos registrados.';
  static const historyMore = 'Cargar más';
  static const historyAuthorized = 'Ingreso autorizado';
  static const historyDenied = 'Ingreso rechazado';
  static const biometricsTitle = 'Desbloquear con huella o rostro';
  static const biometricsSubtitle =
      'Pide tu huella o rostro al abrir la app. Tu huella nunca sale del '
      'teléfono.';
  static const biometricsError = 'No se pudo cambiar el desbloqueo.';
  static const lockedBadge = 'Autenticación biométrica';
  static const lockedTitle = 'Identidad digital bloqueada';
  static const lockedBody =
      'Confirma con tu huella, rostro o el PIN del teléfono para continuar.';
  static const unlock = 'Desbloquear';
  static const notificationsTitle = 'Avisos';
  static const notificationsEmpty = 'No tienes avisos.';
  static const notificationsPendingPrefix = 'Tienes';
  static const notificationsPendingSuffix = 'avisos sin leer';
  static const notificationDetail = 'Detalle del aviso';
  static const notificationCause = 'Causa';
  static const notificationPlace = 'Puerta';
  static const notificationWhen = 'Fecha y hora del intento';
  static const notificationSupport = 'A quién acudir';
  static const see = 'Ver';
  static const notificationsDenials = 'Denegaciones';
  static const notificationsAlerts = 'Alertas';
  static const accessDenied = 'Acceso denegado';
  static const securityAlert = 'Alerta de seguridad';
  static const securityAlertHelp =
      'Detectamos una señal de posible uso sospechoso de tu credencial. No '
      'prueba un ataque, pero si no reconoces este intento, acude al canal de '
      'soporte.';
  static const alertsBannerOne = 'Tienes una alerta de seguridad sin leer';
  static const alertsBannerManyPrefix = 'Tienes';
  static const alertsBannerManySuffix = 'alertas de seguridad sin leer';
  static const alertsBannerHelp = 'Revisa si reconoces el intento de ingreso.';
  static const review = 'Revisar';
}
