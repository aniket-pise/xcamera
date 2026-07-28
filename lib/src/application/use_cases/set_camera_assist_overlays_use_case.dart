// lib/src/application/use_cases/set_camera_assist_overlays_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring Focus Peaking outlines and Zebra Stripes.
///
/// This use case activates/deactivates C++ camera assistance image analysis filters
/// to highlight high-frequency edge details or overexposed/underexposed areas.
class SetCameraAssistOverlaysUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetCameraAssistOverlaysUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetCameraAssistOverlaysUseCase(this.cameraRepository);

  /// Configures camera assistant filter flags for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [focusPeaking]: Set to true to highlight sharp details in bright outline.
  /// - [zebraStripes]: Set to true to overlay scrolling diag stripe warning patterns.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  }) async {
    return await cameraRepository.setCameraAssistOverlays(
      textureId: textureId,
      focusPeaking: focusPeaking,
      zebraStripes: zebraStripes,
    );
  }
}
