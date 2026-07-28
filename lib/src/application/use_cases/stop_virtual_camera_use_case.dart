// lib/src/application/use_cases/stop_virtual_camera_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for stopping the virtual camera.
///
/// This use case stops streaming frames to the local loopback v4l2loopback output device node.
class StopVirtualCameraUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopVirtualCameraUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopVirtualCameraUseCase(this.cameraRepository);

  /// Stops streaming frames to the virtual camera device.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({required int textureId}) async {
    return await cameraRepository.stopVirtualCamera(textureId: textureId);
  }
}
