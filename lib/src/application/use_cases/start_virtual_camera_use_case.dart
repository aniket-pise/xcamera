// lib/src/application/use_cases/start_virtual_camera_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for streaming camera output to a virtual camera device node.
///
/// This use case registers and streams the processed frames from the camera stream
/// onto a local loopback v4l2loopback output device node.
class StartVirtualCameraUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StartVirtualCameraUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StartVirtualCameraUseCase(this.cameraRepository);

  /// Starts streaming frames to the specified virtual camera device.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [deviceNode]: The virtual camera node path (e.g. "/dev/video10").
  ///
  /// Returns a [Future] that completes with true if the virtual camera was successfully started, false otherwise.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<bool> call({
    required int textureId,
    required String deviceNode,
  }) async {
    return await cameraRepository.startVirtualCamera(
      textureId: textureId,
      deviceNode: deviceNode,
    );
  }
}
