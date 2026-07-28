// lib/src/application/use_cases/set_rotation_and_mirror_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring frame rotation and mirroring.
///
/// This use case applies native C++ SIMD transformations to rotate (0, 90, 180, 270 degrees)
/// or horizontally mirror the frame output of the given texture stream.
class SetRotationAndMirrorUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetRotationAndMirrorUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetRotationAndMirrorUseCase(this.cameraRepository);

  /// Configures rotation and mirror parameters for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [rotation]: The rotation angle in degrees (must be 0, 90, 180, or 270).
  /// - [mirror]: Set to true to enable horizontal mirroring, false to disable.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required int rotation,
    required bool mirror,
  }) async {
    return await cameraRepository.setRotationAndMirror(
      textureId: textureId,
      rotation: rotation,
      mirror: mirror,
    );
  }
}
