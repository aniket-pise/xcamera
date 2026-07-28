// lib/src/application/use_cases/set_control_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for setting a hardware V4L2 control value by control ID.
///
/// This use case adjusts specific camera parameters (like brightness, contrast, focus)
/// by writing the value down to the device control via the camera repository.
class SetControlUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetControlUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetControlUseCase(this.cameraRepository);

  /// Executes the control update operation on the V4L2 camera device.
  ///
  /// Parameters:
  /// - [deviceNode]: The file path of the camera device (e.g. "/dev/video0").
  /// - [controlId]: The V4L2 control ID.
  /// - [value]: The integer value to apply to the control.
  ///
  /// Returns a [Future] that completes with true if the setting was successfully applied, false otherwise.
  ///
  /// Throws a [CameraException] if the operation fails due to driver or system errors.
  Future<bool> call({
    required String deviceNode,
    required int controlId,
    required int value,
  }) async {
    return await cameraRepository.setControl(
      deviceNode: deviceNode,
      controlId: controlId,
      value: value,
    );
  }
}
