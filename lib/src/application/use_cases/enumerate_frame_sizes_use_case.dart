// lib/src/application/use_cases/enumerate_frame_sizes_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/value_objects/frame_size.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for enumerating all supported resolution sizes for a specific
/// device and pixel format.
///
/// This use case queries the camera device for all supported frame sizes
/// (resolutions) for the specified pixel format. It provides detailed
/// size information including discrete values, continuous ranges, or
/// stepwise ranges depending on the device's capabilities.
///
/// Under the hood, this queries the driver for both discrete frame sizes
/// as well as continuous and stepwise range sizes. The deep scan option
/// allows for additional system queries to gather supplementary information.
class EnumerateFrameSizesUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates an [EnumerateFrameSizesUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const EnumerateFrameSizesUseCase(this.cameraRepository);

  /// Executes the resolution enumeration.
  ///
  /// This method queries the camera device for all frame sizes supported
  /// by the specified pixel format. The size type (discrete, continuous,
  /// or stepwise) is determined by the device's capabilities.
  ///
  /// Parameters:
  /// - [deviceNode]: The file path to the target camera device
  ///   (e.g., `/dev/video0`).
  /// - [pixelFormatBitmask]: The FourCC integer code corresponding to the
  ///   desired video format.
  /// - [deepScan]: If `true`, queries additional system parameters for
  ///   full hardware evaluation. Defaults to `false`.
  ///
  /// Returns a [Future] that completes with a list of [FrameSize] objects
  /// describing the supported resolutions for the specified format.
  ///
  /// Throws a [CameraException] if the device query fails due to invalid
  /// parameters, device disconnection, or other system-level errors.
  Future<List<FrameSize>> call({
    required String deviceNode,
    required int pixelFormatBitmask,
    bool deepScan = false,
  }) async {
    return await cameraRepository.enumerateFrameSizes(
      deviceNode: deviceNode,
      pixelFormatBitmask: pixelFormatBitmask,
      deepScan: deepScan,
    );
  }
}
