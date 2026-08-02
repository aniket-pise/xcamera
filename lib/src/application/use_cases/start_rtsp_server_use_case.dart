// lib/src/application/use_cases/start_rtsp_server_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for starting a built-in RTSP streaming server.
///
/// This use case launches a background RTSP server streaming the feed
/// of the specified texture ID to network clients.
class StartRtspServerUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StartRtspServerUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StartRtspServerUseCase(this.cameraRepository);

  /// Executes the start RTSP server request.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID of the camera session,
  ///   previously obtained from [InitializeUseCase].
  /// - [port]: The port number for the RTSP server to listen on.
  /// - [path]: The endpoint path for the RTSP stream.
  ///
  /// Returns a [Future] that completes when the RTSP server starts.
  ///
  /// Throws a [CameraException] if starting the server fails due to
  /// port conflicts or system-level errors.
  Future<void> call({
    required int textureId,
    required int port,
    required String path,
  }) async {
    return await cameraRepository.startRtspServer(
      textureId: textureId,
      port: port,
      path: path,
    );
  }
}
