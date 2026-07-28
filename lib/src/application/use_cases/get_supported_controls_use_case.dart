// lib/src/application/use_cases/get_supported_controls_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/v4l2_control.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for retrieving all supported hardware V4L2 controls for a device node.
///
/// This use case queries the underlying V4L2 device via the camera repository
/// to discover all adjustable camera settings (such as brightness, contrast, focus, exposure).
class GetSupportedControlsUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [GetSupportedControlsUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const GetSupportedControlsUseCase(this.cameraRepository);

  /// Executes the lookup to fetch the supported V4L2 hardware controls.
  ///
  /// Parameters:
  /// - [deviceNode]: The file path of the camera device (e.g. "/dev/video0").
  ///
  /// Returns a [Future] that completes with a list of [V4L2Control] entities.
  ///
  /// Throws a [CameraException] if the operation fails due to driver or system errors.
  Future<List<V4L2Control>> call(String deviceNode) async {
    return await cameraRepository.getSupportedControls(deviceNode);
  }
}
