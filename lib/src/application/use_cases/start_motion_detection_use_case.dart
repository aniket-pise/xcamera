// lib/src/application/use_cases/start_motion_detection_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for starting native motion detection.
///
/// This use case activates the C++ background thread luminance change detection algorithm
/// for the specified texture stream using the provided threshold value.
class StartMotionDetectionUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StartMotionDetectionUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StartMotionDetectionUseCase(this.cameraRepository);

  /// Activates motion detection on the given camera texture preview.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [threshold]: The pixel luminance change sensitivity threshold (0 to 255).
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    int threshold = 25,
  }) async {
    return await cameraRepository.startMotionDetection(
      textureId: textureId,
      threshold: threshold,
    );
  }
}
