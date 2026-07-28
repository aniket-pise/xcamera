// lib/src/application/use_cases/set_night_vision_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring low-light Night Vision mode.
///
/// This use case enables or disables native adaptive CLAHE contrast enhancement
/// for high visibility under extremely low light sensor environments.
class SetNightVisionUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetNightVisionUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetNightVisionUseCase(this.cameraRepository);

  /// Configures night vision filter status for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [enable]: Set to true to activate night vision CLAHE, false to deactivate.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required bool enable,
  }) async {
    return await cameraRepository.setNightVision(
      textureId: textureId,
      enable: enable,
    );
  }
}
