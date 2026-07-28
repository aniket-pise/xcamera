// lib/src/application/use_cases/save_pre_roll_video_use_case.dart

import 'package:cross_file/cross_file.dart';

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for flushing encoded video frames from RAM buffer to an MP4 file.
///
/// This use case writes the historical pre-incident video buffer of the given
/// duration from system RAM onto a physical file location.
class SavePreRollVideoUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SavePreRollVideoUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SavePreRollVideoUseCase(this.cameraRepository);

  /// Saves the pre-roll RAM video buffer to an MP4 file.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [outputPath]: The file path destination where the MP4 video should be saved.
  /// - [duration]: The time duration of pre-roll video to save.
  ///
  /// Returns a [Future] that completes with a cross-platform [XFile] of the saved video.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<XFile> call({
    required int textureId,
    required String outputPath,
    required Duration duration,
  }) async {
    return await cameraRepository.savePreRollVideo(
      textureId: textureId,
      outputPath: outputPath,
      duration: duration,
    );
  }
}
