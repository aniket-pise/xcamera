// lib/src/application/use_cases/stop_motion_detection_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for stopping motion detection.
///
/// This use case deactivates the C++ background thread luminance change detection algorithm
/// for the specified texture stream.
class StopMotionDetectionUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopMotionDetectionUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopMotionDetectionUseCase(this.cameraRepository);

  /// Deactivates motion detection on the given camera texture preview.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({required int textureId}) async {
    return await cameraRepository.stopMotionDetection(textureId: textureId);
  }
}
