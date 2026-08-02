// lib/src/application/use_cases/stop_rtsp_server_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for stopping the built-in RTSP streaming server.
///
/// This use case shuts down the active RTSP server for the specified
/// texture ID and releases server resources.
class StopRtspServerUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopRtspServerUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopRtspServerUseCase(this.cameraRepository);

  /// Executes the stop RTSP server request.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID of the camera session,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the RTSP server has stopped.
  ///
  /// Throws a [CameraException] if stopping the server fails due to
  /// system-level errors.
  Future<void> call(int textureId) async {
    return await cameraRepository.stopRtspServer(textureId: textureId);
  }
}
