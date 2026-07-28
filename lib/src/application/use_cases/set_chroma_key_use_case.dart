// lib/src/application/use_cases/set_chroma_key_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring green screen chroma key background removal.
///
/// This use case enables or disables pure C++ chroma key filtering to dynamically key out
/// uniform green/blue background color areas.
class SetChromaKeyUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetChromaKeyUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetChromaKeyUseCase(this.cameraRepository);

  /// Configures chroma key green screen filter status for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [enable]: Set to true to activate background keying, false to deactivate.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required bool enable,
  }) async {
    return await cameraRepository.setChromaKey(
      textureId: textureId,
      enable: enable,
    );
  }
}
