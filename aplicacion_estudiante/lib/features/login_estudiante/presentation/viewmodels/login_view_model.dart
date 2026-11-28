import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/platform/abrir_pagina_publica.dart';
import '../../domain/entities/flujo_login.dart';
import '../../domain/usecases/consultar_estado_google_use_case.dart';
import '../../domain/usecases/iniciar_google_use_case.dart';
import '../../domain/usecases/obtener_captcha_use_case.dart';
import '../../domain/usecases/verificar_intranet_use_case.dart';
import '../states/login_state.dart';

final class LoginViewModel {
  LoginViewModel({
    required ObtenerCaptchaUseCase obtenerCaptchaUseCase,
    required VerificarIntranetUseCase verificarIntranetUseCase,
    required IniciarGoogleUseCase iniciarGoogleUseCase,
    required ConsultarEstadoGoogleUseCase consultarEstadoGoogleUseCase,
    this.soloIntranet = true,
    Future<bool> Function(Uri) abrirAutorizacion = abrirPaginaPublica,
  }) : _obtenerCaptchaUseCase = obtenerCaptchaUseCase,
       _verificarIntranetUseCase = verificarIntranetUseCase,
       _iniciarGoogleUseCase = iniciarGoogleUseCase,
       _consultarEstadoGoogleUseCase = consultarEstadoGoogleUseCase,
       _abrirAutorizacion = abrirAutorizacion {
    _emitir(const LoginInitialState());
  }

  final bool soloIntranet;
  final ObtenerCaptchaUseCase _obtenerCaptchaUseCase;
  final VerificarIntranetUseCase _verificarIntranetUseCase;
  final IniciarGoogleUseCase _iniciarGoogleUseCase;
  final ConsultarEstadoGoogleUseCase _consultarEstadoGoogleUseCase;
  final Future<bool> Function(Uri) _abrirAutorizacion;

  final _stateController = StreamController<LoginState>.broadcast();
  LoginState _estadoActual = const LoginInitialState();

  bool _pollingActivo = false;
  bool _descartado = false;
  int _generacionPolling = 0;

  Stream<LoginState> get estado => _stateController.stream;
  LoginState get estadoActual => _estadoActual;

  void _emitir(LoginState nuevoEstado) {
    if (_descartado) return;
    _estadoActual = nuevoEstado;
    if (!_stateController.isClosed) {
      _stateController.add(nuevoEstado);
    }
  }

  /// 1. Carga el CAPTCHA institucional.
  Future<void> cargarCaptcha() async {
    _cancelarPolling();
    _emitir(const LoginCargandoCaptchaState());

    try {
      final captcha = await _obtenerCaptchaUseCase();
      _emitir(LoginCaptchaListoState(captcha));
    } on Failure catch (e) {
      _emitir(LoginErrorState(mensaje: e.message));
    } catch (_) {
      _emitir(
        const LoginErrorState(
          mensaje: 'Error inesperado al obtener el CAPTCHA.',
        ),
      );
    }
  }

  /// Verifica la intranet e inicia sesión directamente en esta variante.
  Future<void> verificarIntranet({
    required String transaccionId,
    required String codigo,
    required String contrasena,
    required String captcha,
  }) async {
    final codigoLimpio = codigo.trim();
    final contrasenaLimpia = contrasena.trim();
    final captchaLimpio = captcha.trim();

    if (codigoLimpio.length != 10) {
      _emitir(
        const LoginErrorState(
          mensaje: 'El código institucional debe tener 10 dígitos.',
        ),
      );
      return;
    }

    if (contrasenaLimpia.isEmpty || contrasenaLimpia.length > 6) {
      _emitir(
        const LoginErrorState(
          mensaje: 'La contraseña de intranet debe tener de 1 a 6 dígitos.',
        ),
      );
      return;
    }

    if (captchaLimpio.isEmpty || captchaLimpio.length > 5) {
      _emitir(
        const LoginErrorState(
          mensaje: 'El CAPTCHA debe tener entre 1 y 5 caracteres.',
        ),
      );
      return;
    }

    _emitir(const LoginVerificandoIntranetState());

    try {
      final verificacion = await _verificarIntranetUseCase(
        transaccionId: transaccionId,
        codigo: codigoLimpio,
        contrasena: contrasenaLimpia,
        captcha: captchaLimpio,
      );

      if (soloIntranet) {
        final sesion = verificacion.sesion;
        if (sesion == null) {
          _emitir(
            const LoginErrorState(
              mensaje:
                  'El servidor no corresponde a la versión con acceso por intranet. Contacta con soporte.',
            ),
          );
          return;
        }
        _emitir(LoginExitosoState(sesion.usuario));
        return;
      }
      // Flujo conservado para pruebas de la implementación anterior.
      await _prepararGoogle(verificacion);
    } on Failure catch (e) {
      _emitir(LoginErrorState(mensaje: e.message));
    } catch (_) {
      _emitir(
        const LoginErrorState(
          mensaje: 'Ocurrió un error al verificar con la intranet.',
        ),
      );
    }
  }

  /// 3. Obtiene la URL de Google y emite el estado LoginGooglePreparadoState.
  Future<void> _prepararGoogle(VerificacionIntranet verificacion) async {
    try {
      final autorizacion = await _iniciarGoogleUseCase(
        verificacionIntranetId: verificacion.verificacionIntranetId,
      );

      _emitir(
        LoginGooglePreparadoState(
          transaccionId: autorizacion.transaccionId,
          urlAutorizacion: autorizacion.urlAutorizacion,
          expiraEn: autorizacion.expiraEn,
          codigo: verificacion.codigo,
          nombreApellidos: verificacion.nombreApellidos,
          escuelaProfesional: verificacion.escuelaProfesional,
        ),
      );
    } on Failure catch (e) {
      _emitir(LoginErrorState(mensaje: e.message));
    } catch (_) {
      _emitir(
        const LoginErrorState(
          mensaje: 'No se pudo preparar la autenticación con Google.',
        ),
      );
    }
  }

  /// 4. Acción directa del botón «Continuar con Google»: abre el navegador e inicia polling.
  Future<void> ejecutarContinuarGoogle({
    required Uri urlAutorizacion,
    required String transaccionId,
    required DateTime expiraEn,
  }) async {
    _cancelarPolling();
    final generacion = _generacionPolling;
    _emitir(
      LoginEsperandoGoogleState(
        transaccionId: transaccionId,
        urlAutorizacion: urlAutorizacion,
      ),
    );

    if (!await abrirNavegadorGoogle(urlAutorizacion) ||
        _descartado ||
        generacion != _generacionPolling) {
      return;
    }
    unawaited(
      _iniciarPollingSecuencial(
        transaccionId: transaccionId,
        expiraEn: expiraEn,
      ),
    );
  }

  /// En iOS, abre Safari dentro de la app. Solo acepta el proveedor esperado.
  Future<bool> abrirNavegadorGoogle(Uri url) async {
    var abierta = false;
    try {
      if (url.scheme == 'https' &&
          url.host == 'accounts.google.com' &&
          url.userInfo.isEmpty &&
          url.port == 443) {
        abierta = await _abrirAutorizacion(url);
      }
    } catch (_) {
      abierta = false;
    }
    if (!abierta) {
      _cancelarPolling();
      _emitir(
        const LoginErrorState(
          mensaje: 'No se pudo abrir el navegador. Vuelve a intentarlo.',
        ),
      );
    }
    return abierta;
  }

  /// Expone la espera del resultado de Google solo para las pruebas, sin
  /// abrir el navegador.
  @visibleForTesting
  Future<void> esperarResultadoGoogle({
    required String transaccionId,
    required DateTime expiraEn,
  }) {
    return _iniciarPollingSecuencial(
      transaccionId: transaccionId,
      expiraEn: expiraEn,
    );
  }

  /// 5. Polling secuencial: espera al menos 2s entre respuestas sin solapamientos.
  Future<void> _iniciarPollingSecuencial({
    required String transaccionId,
    required DateTime expiraEn,
  }) async {
    _cancelarPolling();
    if (_descartado) return;
    final generacion = _generacionPolling;
    _pollingActivo = true;

    while (_pollingActivo && generacion == _generacionPolling) {
      if (DateTime.now().isAfter(expiraEn)) {
        _pollingActivo = false;
        _emitir(
          const LoginErrorState(
            mensaje: 'El tiempo límite para autenticar con Google ha expirado.',
          ),
        );
        return;
      }

      await Future<void>.delayed(const Duration(seconds: 2));
      if (!_pollingActivo || generacion != _generacionPolling) break;

      // Verificación de expiración tras la espera
      if (DateTime.now().isAfter(expiraEn)) {
        _pollingActivo = false;
        _emitir(
          const LoginErrorState(
            mensaje: 'El tiempo límite para autenticar con Google ha expirado.',
          ),
        );
        return;
      }

      try {
        final resultado = await _consultarEstadoGoogleUseCase(transaccionId);
        if (!_pollingActivo || generacion != _generacionPolling) return;

        switch (resultado.estado) {
          case EstadoGoogle.pendiente:
          case EstadoGoogle.procesando:
            break;

          case EstadoGoogle.completa:
            _pollingActivo = false;
            if (resultado.sesion != null) {
              _emitir(LoginExitosoState(resultado.sesion!.usuario));
            } else {
              _emitir(
                const LoginErrorState(
                  mensaje: 'No se recibió la sesión del estudiante.',
                ),
              );
            }
            return;

          case EstadoGoogle.error:
            _pollingActivo = false;
            _emitir(
              LoginErrorState(
                mensaje:
                    resultado.errorMensaje ??
                    'Error al completar autenticación con Google.',
              ),
            );
            return;
        }
      } on NetworkFailure {
        // Corte momentáneo de red (por ejemplo, la app quedó en segundo plano
        // mientras el usuario elegía su cuenta en Google): no se aborta el
        // inicio de sesión; se vuelve a consultar en la siguiente vuelta.
        // El límite de tiempo (expiraEn) evita reintentar indefinidamente.
        continue;
      } on Failure catch (e) {
        if (generacion != _generacionPolling) return;
        _pollingActivo = false;
        _emitir(LoginErrorState(mensaje: e.message));
        return;
      } catch (_) {
        // Error inesperado: también se reintenta en la siguiente vuelta.
      }
    }
  }

  void _cancelarPolling() {
    _pollingActivo = false;
    _generacionPolling++;
  }

  void dispose() {
    if (_descartado) return;
    _descartado = true;
    _cancelarPolling();
    _stateController.close();
  }
}
