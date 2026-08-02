// lib/src/application/use_cases/stop_http_mjpeg_server_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for stopping the built-in HTTP MJPEG streaming server.
///
/// This use case shuts down the active HTTP MJPEG server for the specified
/// texture ID and releases server resources.
class StopHttpMjpegServerUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopHttpMjpegServerUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopHttpMjpegServerUseCase(this.cameraRepository);

  /// Executes the stop HTTP MJPEG server request.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID of the camera session,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the HTTP server has stopped.
  ///
  /// Throws a [CameraException] if stopping the server fails due to
  /// system-level errors.
  Future<void> call(int textureId) async {
    return await cameraRepository.stopHttpMjpegServer(textureId: textureId);
  }
}
