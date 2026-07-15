// lib/src/application/use_cases/start_streaming_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';
import '../../presentation/widgets/camera_preview.dart';

import 'initialize_use_case.dart';
import 'stop_streaming_use_case.dart';

/// Use case for starting the native V4L2 hardware capture and presentation loop.
///
/// This use case initializes the video capture stream by opening the device
/// stream, configuring parameters (width, height, format), and spawning a
/// background thread to copy frames into the GPU texture.
///
/// After successful execution, the camera feed is rendered to the specified
/// texture and can be displayed using [CameraPreview] or other texture-based
/// widgets.
class StartStreamingUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StartStreamingUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StartStreamingUseCase(this.cameraRepository);

  /// Executes the start of the video capture and streaming loop.
  ///
  /// This method opens the camera device, configures the stream parameters,
  /// and starts the background capture thread. The stream continues until
  /// [StopStreamingUseCase] is called.
  ///
  /// Parameters:
  /// - [textureId]: The target Flutter pixel buffer texture, previously
  ///   obtained from [InitializeUseCase].
  /// - [node]: The file path to the camera device (e.g., `/dev/video0`).
  /// - [width]: The target resolution width in pixels.
  /// - [height]: The target resolution height in pixels.
  /// - [pixelFormat]: The FourCC format integer code.
  ///
  /// Returns a [Future] that completes when the background thread starts
  /// capturing and streaming frames to the texture.
  ///
  /// Throws a [CameraException] if streaming fails due to:
  /// - Invalid parameters
  /// - Device disconnection
  /// - Resource allocation failures
  /// - System-level errors
  Future<void> call({
    required int textureId,
    required String node,
    required int width,
    required int height,
    required int pixelFormat,
  }) async {
    return await cameraRepository.startStreaming(
      textureId: textureId,
      node: node,
      width: width,
      height: height,
      pixelFormat: pixelFormat,
    );
  }
}
