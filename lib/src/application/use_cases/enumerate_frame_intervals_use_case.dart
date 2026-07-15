// lib/src/application/use_cases/enumerate_frame_intervals_use_case.dart

import 'dart:ui';

import '../../core/errors/camera_exception.dart';
import '../../domain/value_objects/frame_interval.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for enumerating the supported frame rates and intervals for a
/// given resolution and format.
///
/// This use case queries the camera device for all supported frame intervals
/// (frame rates) for the specified pixel format and frame size combination.
/// It provides detailed timing information including discrete values,
/// continuous ranges, or stepwise ranges depending on the device's
/// capabilities.
///
/// The returned frame intervals can be used to configure the streaming
/// session with the desired frame rate.
class EnumerateFrameIntervalsUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates an [EnumerateFrameIntervalsUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const EnumerateFrameIntervalsUseCase(this.cameraRepository);

  /// Executes the frame interval lookup.
  ///
  /// This method queries the camera device for all frame intervals supported
  /// by the specified format and resolution combination. The interval type
  /// (discrete, continuous, or stepwise) is determined by the device's
  /// capabilities.
  ///
  /// Parameters:
  /// - [deviceNode]: The file path to the target camera device
  ///   (e.g., `/dev/video0`).
  /// - [pixelFormatBitmask]: The FourCC integer code corresponding to the
  ///   desired video format.
  /// - [frameSize]: The dimensions of the targeted video stream.
  ///
  /// Returns a [Future] that completes with a list of [FrameInterval]
  /// instances describing the supported timing capabilities for the
  /// specified resolution and format.
  ///
  /// Throws a [CameraException] if the device query fails due to invalid
  /// parameters, device disconnection, or other system-level errors.
  Future<List<FrameInterval>> call({
    required String deviceNode,
    required int pixelFormatBitmask,
    required Size frameSize,
  }) async {
    return await cameraRepository.enumerateFrameIntervals(
      deviceNode: deviceNode,
      pixelFormatBitmask: pixelFormatBitmask,
      frameSize: frameSize,
    );
  }
}
