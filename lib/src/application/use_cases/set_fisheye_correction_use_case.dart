// lib/src/application/use_cases/set_fisheye_correction_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring wide-angle lens distortion correction.
///
/// This use case enables or disables native fish-eye barrel distortion correction
/// based on pre-calibrated lens coefficients.
class SetFisheyeCorrectionUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetFisheyeCorrectionUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetFisheyeCorrectionUseCase(this.cameraRepository);

  /// Configures wide-angle distortion corrector status for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [enable]: Set to true to activate fisheye correction, false to deactivate.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required bool enable,
  }) async {
    return await cameraRepository.setFisheyeCorrection(
      textureId: textureId,
      enable: enable,
    );
  }
}
