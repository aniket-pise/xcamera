// lib/src/application/use_cases/set_watermark_config_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring OSD watermark text and timestamp overlay.
///
/// This use case adjusts the text and clock timestamp overlay burned directly
/// onto output video frame buffers in-place.
class SetWatermarkConfigUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetWatermarkConfigUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetWatermarkConfigUseCase(this.cameraRepository);

  /// Configures watermark parameters for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [text]: The text string to draw onto frames.
  /// - [enableTimestamp]: Set to true to enable the clock timestamp burn-in, false to suppress it.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  }) async {
    return await cameraRepository.setWatermarkConfig(
      textureId: textureId,
      text: text,
      enableTimestamp: enableTimestamp,
    );
  }
}
