// lib/src/application/use_cases/get_available_cameras_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/camera_description.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for retrieving a list of all available camera devices on the
/// host system.
///
/// This use case coordinates the query down to the hardware driver layer to
/// extract metadata such as device node, camera name, and supported device
/// capabilities. It serves as the application layer's interface for device
/// discovery.
///
/// The returned camera descriptions are used as references for subsequent
/// operations such as initialization, format enumeration, and streaming.
class GetAvailableCamerasUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [GetAvailableCamerasUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const GetAvailableCamerasUseCase(this.cameraRepository);

  /// Executes the lookup to fetch descriptions of all connected camera devices.
  ///
  /// This method discovers and enumerates all video capture devices
  /// (e.g., webcams, capture cards) connected to the system. The returned
  /// list contains detailed information about each device.
  ///
  /// Returns a [Future] that completes with a list of [CameraDescription]
  /// entities, each containing detailed information about a detected
  /// camera device including its system node, driver information, and
  /// hardware capabilities.
  ///
  /// Throws a [CameraException] if device enumeration fails due to
  /// permission issues, driver problems, or other system-level errors.
  Future<List<CameraDescription>> call() async {
    return await cameraRepository.getAvailableCameras();
  }
}
