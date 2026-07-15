// lib/src/application/use_cases/start_image_stream_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';
import 'stop_image_stream_use_case.dart';

/// Use case for starting the image stream on the camera.
///
/// This use case starts the continuous image streaming on the camera.
/// This is typically used when the application needs to process
/// camera frames in real-time, such as for computer vision tasks,
/// augmented reality overlays, or custom image processing pipelines.
///
/// The camera continues to function normally, and this method simply
/// enables the delivery of image frames to the application.
///
/// To stop the image stream, use [StopImageStreamUseCase].
class StartImageStreamUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StartImageStreamUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StartImageStreamUseCase(this.cameraRepository);

  /// Executes the start of the image stream.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to start image streaming for,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the image stream has been
  /// started.
  ///
  /// Throws a [CameraException] if the texture ID is not valid or if
  /// the image stream cannot be started for other reasons.
  Future<void> call(int textureId) async {
    return await cameraRepository.startImageStream(textureId);
  }
}
