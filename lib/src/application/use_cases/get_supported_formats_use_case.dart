// lib/src/application/use_cases/get_supported_formats_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/camera_description.dart';
import '../../domain/repositories/camera_repository.dart';
import '../../domain/value_objects/video_format.dart';

import 'get_available_cameras_use_case.dart';

/// Use case for querying all supported video formats, resolutions, and
/// frame rates for a specific camera.
///
/// This use case retrieves the complete format capabilities of a camera
/// device, including pixel formats, resolutions, and frame rates. It helps
/// UI layers understand the available format combinations on the target
/// camera device.
///
/// The returned video formats can be used to configure the streaming
/// session with the desired format and resolution.
class GetSupportedFormatsUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [GetSupportedFormatsUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const GetSupportedFormatsUseCase(this.cameraRepository);

  /// Executes the format lookup for the specified [camera] device.
  ///
  /// This method queries the camera device for all supported video formats,
  /// including pixel formats, resolutions, and frame rates. The returned
  /// list represents the complete format capabilities of the device.
  ///
  /// Parameters:
  /// - [camera]: The [CameraDescription] of the camera to query,
  ///   obtained from [GetAvailableCamerasUseCase].
  ///
  /// Returns a [Future] that completes with a list of supported
  /// [VideoFormat] options describing the available format combinations.
  ///
  /// Throws a [CameraException] if the format query fails due to
  /// device disconnection, driver issues, or other system-level errors.
  Future<List<VideoFormat>> call(CameraDescription camera) async {
    return await cameraRepository.getSupportedFormats(camera);
  }
}
