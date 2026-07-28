// lib/src/application/use_cases/set_digital_zoom_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for configuring digital zoom level and pan sub-rectangle cropping.
///
/// This use case applies native C++ SIMD cropping and interpolation parameters
/// to digitally scale and position the region of interest for the camera stream.
class SetDigitalZoomUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [SetDigitalZoomUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const SetDigitalZoomUseCase(this.cameraRepository);

  /// Configures digital zoom and pan values for the active texture stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [zoom]: The zoom scaling factor (e.g. 1.0 to 8.0).
  /// - [panX]: The horizontal offset (-1.0 to 1.0).
  /// - [panY]: The vertical offset (-1.0 to 1.0).
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> call({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  }) async {
    return await cameraRepository.setDigitalZoom(
      textureId: textureId,
      zoom: zoom,
      panX: panX,
      panY: panY,
    );
  }
}
