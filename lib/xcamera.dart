// lib/xcamera.dart

import 'src/domain/entities/camera_description.dart';
import 'src/core/di/service_locator.dart';
import 'src/application/use_cases/get_available_cameras_use_case.dart';

export 'src/domain/entities/camera_description.dart';
export 'src/domain/entities/camera_image.dart';
export 'src/domain/entities/v4l2_control.dart';
export 'src/domain/entities/device_connection.dart';
export 'src/domain/entities/motion_snapshot.dart';
export 'src/domain/entities/performance_metrics.dart';
export 'src/domain/value_objects/device_capability.dart';
export 'src/domain/value_objects/video_format.dart';
export 'src/domain/value_objects/frame_size.dart';
export 'src/domain/value_objects/frame_interval.dart';
export 'package:cross_file/cross_file.dart';
export 'src/core/errors/camera_exception.dart';
export 'src/domain/repositories/camera_repository.dart';
export 'src/presentation/controller/camera_controller.dart' show CameraController, ResolutionPreset, CameraValue;
export 'src/presentation/widgets/camera_preview.dart';

/// Enumerates all available video capture devices connected to the host system.
///
/// This function initializes the service locator and executes the use case
/// that discovers and returns descriptions for all video capture devices
/// (e.g., webcams, capture cards) currently connected to the system.
///
/// Returns a [Future] that completes with a list of [CameraDescription]
/// objects, each containing detailed information about a detected camera
/// device including its system node, driver information, and hardware
/// capabilities.
///
/// Throws a [CameraException] if device enumeration fails due to
/// permission issues, driver problems, or other system-level errors.
Future<List<CameraDescription>> availableCameras() async {
  // Initialize the dependency injection container for the camera module.
  initServiceLocator();

  // Execute the use case that retrieves the list of available cameras.
  return sl<GetAvailableCamerasUseCase>()();
}
