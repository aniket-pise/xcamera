// lib/src/application/use_cases/initialize_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/camera_description.dart';
import '../../domain/repositories/camera_repository.dart';

import 'get_available_cameras_use_case.dart';

/// Use case for initializing a camera device and registering its native GPU
/// rendering texture.
///
/// This use case handles the allocation of hardware and plugin resources,
/// registering a new texture ID inside the Flutter engine to enable frame
/// streaming. The initialization process sets up the camera device for
/// capture and prepares the texture rendering pipeline.
///
/// The resulting texture ID is used by other use cases for streaming,
/// capturing, and recording operations.
class InitializeUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates an [InitializeUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const InitializeUseCase(this.cameraRepository);

  /// Executes the camera initialization for the specified [camera].
  ///
  /// This method prepares the camera device for capture by:
  /// 1. Opening the device node
  /// 2. Allocating native resources
  /// 3. Registering a GPU texture with the Flutter engine
  ///
  /// Parameters:
  /// - [camera]: The [CameraDescription] of the camera to initialize,
  ///   obtained from [GetAvailableCamerasUseCase].
  ///
  /// Returns a [Future] that completes with the unique registered integer
  /// `textureId`, which is required for subsequent streaming and capture
  /// operations.
  ///
  /// Throws a [CameraException] if initialization fails due to permission
  /// issues, device unavailability, or other system-level errors.
  Future<int> call(CameraDescription camera) async {
    return await cameraRepository.initialize(camera);
  }
}
