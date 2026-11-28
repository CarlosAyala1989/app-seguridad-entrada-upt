import 'package:aplicacion_estudiante/core/auth/secure_session_storage.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/data/datasources/login_estudiante_remote_data_source.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/data/models/flujo_login_dto.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/data/repositories/login_estudiante_repository_impl.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/domain/usecases/consultar_estado_google_use_case.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/domain/usecases/iniciar_google_use_case.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/domain/usecases/obtener_captcha_use_case.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/domain/usecases/verificar_intranet_use_case.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/presentation/states/login_state.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/presentation/viewmodels/login_view_model.dart';
import 'package:aplicacion_estudiante/features/login_estudiante/presentation/views/login_page.dart';
import 'package:aplicacion_estudiante/shared/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class Remoto extends Mock implements LoginEstudianteRemoteDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Remoto remoto;
  late LoginViewModel vm;
  const storage = SecureSessionStorage();
  var roles = <String>['ESTUDIANTE'];
  var incluirSesion = true;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    roles = ['ESTUDIANTE'];
    incluirSesion = true;
    remoto = Remoto();
    when(() => remoto.obtenerCaptcha()).thenAnswer(
      (_) async => CaptchaIntranetDto(
        transaccionId: 'captcha-id',
        imagenBase64:
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        tipoImagen: 'image/png',
        expiraEn: DateTime.now()
            .add(const Duration(minutes: 5))
            .toIso8601String(),
      ),
    );
    when(
      () => remoto.verificarIntranet(
        transaccionId: any(named: 'transaccionId'),
        codigo: any(named: 'codigo'),
        contrasena: any(named: 'contrasena'),
        captcha: any(named: 'captcha'),
      ),
    ).thenAnswer(
      (_) async => VerificacionIntranetDto.fromJson({
        'codigo': '2020000000',
        'nombre_apellidos': 'PRUEBA, ESTUDIANTE',
        'verificacion_intranet_id': 'verificacion-id',
        'verificacion_expira_en': DateTime.now()
            .add(const Duration(minutes: 10))
            .toIso8601String(),
        if (incluirSesion)
          'sesion': {
            'tipo_token': 'Bearer',
            'token_acceso': 'acceso-intranet',
            'token_renovacion': 'renovacion-intranet',
            'token_acceso_expira_en': DateTime.now()
                .add(const Duration(minutes: 15))
                .toIso8601String(),
            'token_renovacion_expira_en': DateTime.now()
                .add(const Duration(days: 7))
                .toIso8601String(),
            'usuario': {
              'id': 1,
              'codigo_institucional': '2020000000',
              'correo_institucional': null,
              'nombres': 'ESTUDIANTE',
              'apellidos': 'PRUEBA',
              'roles': roles,
            },
          },
      }),
    );
    final repo = LoginEstudianteRepositoryImpl(
      remoteDataSource: remoto,
      sessionStorage: storage,
    );
    vm = LoginViewModel(
      obtenerCaptchaUseCase: ObtenerCaptchaUseCase(repo),
      verificarIntranetUseCase: VerificarIntranetUseCase(repo),
      iniciarGoogleUseCase: IniciarGoogleUseCase(repo),
      consultarEstadoGoogleUseCase: ConsultarEstadoGoogleUseCase(repo),
    );
  });
  tearDown(() => vm.dispose());

  Future<void> verificar() => vm.verificarIntranet(
    transaccionId: 'captcha-id',
    codigo: '2020000000',
    contrasena: '123456',
    captcha: '12345',
  );

  test('guarda sesión y usuario sin correo ni llamadas a Google', () async {
    await verificar();
    expect(vm.estadoActual, isA<LoginExitosoState>());
    expect((await storage.leerTokens())?.tokenAcceso, 'acceso-intranet');
    expect(await storage.leerUsuarioJson(), contains('2020000000'));
    verifyNever(
      () => remoto.iniciarGoogle(
        verificacionIntranetId: any(named: 'verificacionIntranetId'),
      ),
    );
  });

  test(
    'una API que no entrega sesión falla sin activar el flujo Google conservado',
    () async {
      incluirSesion = false;
      await verificar();
      expect(vm.estadoActual, isA<LoginErrorState>());
      expect(await storage.leerTokens(), isNull);
      verifyNever(
        () => remoto.iniciarGoogle(
          verificacionIntranetId: any(named: 'verificacionIntranetId'),
        ),
      );
    },
  );

  test(
    'no guarda credenciales de sesión para un rol ajeno a estudiante',
    () async {
      roles = ['SEGURIDAD'];
      await verificar();
      expect(vm.estadoActual, isA<LoginErrorState>());
      expect(await storage.leerTokens(), isNull);
    },
  );

  testWidgets(
    'el formulario entra directamente y no muestra un segundo paso de Google',
    (tester) async {
      var exito = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(viewModel: vm, onLoginExitoso: (_) => exito = true),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.loginContinueGoogle), findsNothing);
      expect(find.textContaining('Paso 1 de 2'), findsNothing);
      final campos = find.byType(TextField);
      await tester.enterText(campos.at(0), '2020000000');
      await tester.enterText(campos.at(1), '123456');
      await tester.enterText(campos.at(2), '12345');
      await tester.ensureVisible(find.text(AppStrings.loginVerify));
      await tester.tap(find.text(AppStrings.loginVerify));
      await tester.pumpAndSettle();
      expect(exito, isTrue);
      expect(find.text(AppStrings.loginContinueGoogle), findsNothing);
    },
  );
}
