// lib/src/application/use_cases/stop_streaming_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'dispose_use_case.dart';
import 'initialize_use_case.dart';
import 'start_streaming_use_case.dart';

/// Use case for stopping the active video streaming background capture loop.
///
/// This use case halts the video capture stream associated with the specified
/// texture ID. It stops the frame-copying thread and closes device streaming
/// interfaces, but preserves the texture allocation so streaming can be
/// resumed later.
///
/// Unlike [DisposeUseCase], this operation does not release the
/// texture resources, allowing the stream to be restarted with
/// [StartStreamingUseCase] without reinitializing the camera.
class StopStreamingUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopStreamingUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopStreamingUseCase(this.cameraRepository);

  /// Executes the stop streaming command.
  ///
  /// This method halts the video capture stream associated with the
  /// specified texture ID. The background capture thread is terminated
  /// and device streaming interfaces are closed.
  ///
  /// Parameters:
  /// - [textureId]: The target texture descriptor to stop streaming,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the background thread has exited
  /// and streaming has been fully stopped.
  ///
  /// Throws a [CameraException] if the stop operation fails due to:
  /// - Invalid texture ID
  /// - No active stream to stop
  /// - System-level errors
  Future<void> call(int textureId) async {
    return await cameraRepository.stopStreaming(textureId);
  }
}
