// lib/src/application/use_cases/stop_image_stream_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for stopping the image stream on the camera.
///
/// This use case stops the continuous image streaming on the camera
/// while keeping the stream active for other operations like recording.
///
/// This is typically used when the application no longer needs to
/// receive image frames for processing or when switching between
/// different camera modes.
class StopImageStreamUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopImageStreamUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopImageStreamUseCase(this.cameraRepository);

  /// Executes the stop of the image stream.
  ///
  /// This method stops the image stream associated with the specified
  /// texture ID. The camera continues to function but does not deliver
  /// image frames for processing.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to stop image streaming for,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the image stream has been
  /// stopped.
  ///
  /// Throws a [CameraException] if the texture ID is not valid.
  Future<void> call(int textureId) async {
    return await cameraRepository.stopImageStream(textureId);
  }
}
