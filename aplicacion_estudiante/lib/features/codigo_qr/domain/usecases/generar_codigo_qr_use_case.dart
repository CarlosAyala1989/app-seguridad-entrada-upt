import '../../../ubicacion/domain/usecases/obtener_ubicacion_confiable_use_case.dart';
import '../entities/codigo_qr.dart';
import '../repositories/codigo_qr_repository.dart';

/// Esta variante solicita el QR sin consultar ni transmitir ubicación.
/// El comportamiento geográfico anterior se conserva para las pruebas.
final class GenerarCodigoQrUseCase {
  const GenerarCodigoQrUseCase({
    required ObtenerUbicacionConfiableUseCase obtenerUbicacion,
    required CodigoQrRepository repository,
    this.sinUbicacion = true,
  }) : _obtenerUbicacion = obtenerUbicacion,
       _repository = repository;

  final bool sinUbicacion;
  final ObtenerUbicacionConfiableUseCase _obtenerUbicacion;
  final CodigoQrRepository _repository;

  Future<CodigoQr> call({bool Function()? puedeContinuar}) async {
    if (puedeContinuar?.call() == false) {
      throw StateError('Generación de QR cancelada');
    }
    if (sinUbicacion) return _repository.generar(null);
    final ubicacion = await _obtenerUbicacion();
    // Una lectura iniciada en primer plano puede terminar después de salir.
    // En ese caso sus coordenadas no se envían al servidor.
    if (puedeContinuar?.call() == false) {
      throw StateError('Generación de QR cancelada');
    }
    return _repository.generar(ubicacion);
  }
}
