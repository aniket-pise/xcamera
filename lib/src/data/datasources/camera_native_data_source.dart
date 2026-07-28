// lib/src/data/datasources/camera_native_data_source.dart

import '../../core/errors/camera_exception.dart';

/// Data source interface for interacting with the native platform plugin
/// method channels.
///
/// This interface defines the low-level communication layer between the
/// Dart application and the native platform implementation (Android, iOS,
/// Linux, etc.). It abstracts the method channel calls and provides
/// a clean API for the repository layer.
///
/// All methods return raw platform data as maps or primitive types,
/// which are then transformed into domain entities by the repository.
abstract class CameraNativeDataSource {
  /// Invokes native device enumeration and returns raw dictionary lists.
  ///
  /// This method queries the platform layer for all available camera devices
  /// and returns their raw properties as a list of maps.
  ///
  /// Returns a [Future] that completes with a list of maps, each containing
  /// raw camera description data from the platform.
  ///
  /// Throws a [CameraException] if enumeration fails due to permission
  /// issues or system-level errors.
  Future<List<Map<String, dynamic>>> getAvailableCameras();

  /// Invokes native resolution and format enumeration for a camera node.
  ///
  /// This method queries the platform for all supported video formats and
  /// resolutions for the specified camera device.
  ///
  /// Parameters:
  /// - [node]: The system file path to the camera device (e.g., `/dev/video0`).
  ///
  /// Returns a [Future] that completes with a list of maps, each containing
  /// raw video format data from the platform.
  ///
  /// Throws a [CameraException] if the format query fails.
  Future<List<Map<String, dynamic>>> getSupportedFormats(String node);

  /// Invokes native frame size enumeration for a camera node and pixel format.
  ///
  /// This method queries the platform for all supported frame sizes
  /// (resolutions) for the specified device and pixel format.
  ///
  /// Parameters:
  /// - [deviceNode]: The system file path to the camera device.
  /// - [pixelFormatBitmask]: The FourCC format specifier code.
  ///
  /// Returns a [Future] that completes with a list of maps, each containing
  /// raw frame size data from the platform.
  ///
  /// Throws a [CameraException] if the size enumeration fails.
  Future<List<Map<String, dynamic>>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
  });

  /// Invokes native frame interval enumeration for a camera node, format,
  /// and resolution.
  ///
  /// This method queries the platform for all supported frame intervals
  /// (frame rates) for the specified device, pixel format, and resolution.
  ///
  /// Parameters:
  /// - [deviceNode]: The system file path to the camera device.
  /// - [pixelFormatBitmask]: The FourCC format specifier code.
  /// - [width]: The target frame width in pixels.
  /// - [height]: The target frame height in pixels.
  ///
  /// Returns a [Future] that completes with a list of maps, each containing
  /// raw frame interval data from the platform.
  ///
  /// Throws a [CameraException] if the interval enumeration fails.
  Future<List<Map<String, dynamic>>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required int width,
    required int height,
  });

  /// Registers and allocates a native texture for the camera stream.
  ///
  /// This method initializes the camera device and registers a GPU texture
  /// with the Flutter engine for rendering camera frames.
  ///
  /// Parameters:
  /// - [node]: The system file path to the camera device.
  ///
  /// Returns a [Future] that completes with the unique registered texture ID.
  ///
  /// Throws a [CameraException] if initialization fails.
  Future<int> initialize(String node);

  /// Starts real-time native camera capturing on a background thread.
  ///
  /// This method opens the camera device, configures the stream parameters,
  /// and begins capturing frames to the specified texture.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID for frame rendering.
  /// - [node]: The system file path to the camera device.
  /// - [width]: The target frame width in pixels.
  /// - [height]: The target frame height in pixels.
  /// - [pixelFormat]: The FourCC format specifier code.
  ///
  /// Returns a [Future] that completes when streaming has started.
  ///
  /// Throws a [CameraException] if streaming fails to start.
  Future<void> startStreaming({
    required int textureId,
    required String node,
    required int width,
    required int height,
    required int pixelFormat,
  });

  /// Temporarily suspends the camera preview updates.
  ///
  /// This method pauses the rendering of camera frames to the texture
  /// without stopping the underlying capture stream. The preview can be
  /// resumed later with [resumePreview].
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to pause preview for.
  ///
  /// Throws a [CameraException] if the texture ID is not valid.
  Future<void> pausePreview(int textureId);

  /// Resumes the camera preview updates after a pause.
  ///
  /// This method resumes rendering camera frames to the texture after a
  /// previous call to [pausePreview]. The capture stream continues
  /// running during the pause, so preview updates resume immediately.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to resume preview for.
  ///
  /// Throws a [CameraException] if the texture ID is not valid.
  Future<void> resumePreview(int textureId);

  /// A stream of raw camera frames from the native side.
  Stream<Map<dynamic, dynamic>> get imageStream;

  /// Starts streaming raw camera frames to the event channel.
  ///
  /// This method is used to start streaming raw camera frames from the
  /// camera. The frames are then sent to the application through the
  /// event channel.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to start image stream for.
  ///
  /// Throws a [CameraException] if starting image stream fails.
  Future<void> startImageStream(int textureId);

  /// Stops streaming raw camera frames to the event channel.
  ///
  /// This method is used to stop streaming raw camera frames from the
  /// camera. The frames are then stopped from being sent to the application
  /// through the event channel.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stop image stream for.
  ///
  /// Throws a [CameraException] if stopping image stream fails.
  Future<void> stopImageStream(int textureId);

  /// Captures the latest frame buffer for snapshot picture.
  ///
  /// This method captures the current frame from the video stream and
  /// returns the file path of the saved PNG image.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to capture from.
  ///
  /// Returns a [Future] that completes with the path to the captured
  /// image file.
  ///
  /// Throws a [CameraException] if capture fails.
  Future<String> takePicture(int textureId);

  /// Starts recording H.264 video.
  ///
  /// This method begins encoding the video stream to an H.264 file.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to record from.
  /// - [enableAudio]: Whether to capture and encode audio from the microphone.
  ///
  /// Returns a [Future] that completes when recording has started.
  ///
  /// Throws a [CameraException] if recording fails to start.
  Future<void> startRecording(int textureId, {bool enableAudio = true});

  /// Pauses the active H.264 video recording.
  ///
  /// This method temporarily suspends the video recording without
  /// finalizing the output file.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID of the recording to pause.
  ///
  /// Returns a [Future] that completes when recording is paused.
  ///
  /// Throws a [CameraException] if pausing fails.
  Future<void> pauseRecording(int textureId);

  /// Resumes the active H.264 video recording.
  ///
  /// This method resumes a previously paused video recording session.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID of the recording to resume.
  ///
  /// Returns a [Future] that completes when recording is resumed.
  ///
  /// Throws a [CameraException] if resuming fails.
  Future<void> resumeRecording(int textureId);

  /// Stops the active H.264 video recording.
  ///
  /// This method finalizes the video recording and closes the output file.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID of the recording to stop.
  ///
  /// Returns a [Future] that completes when recording is stopped.
  ///
  /// Throws a [CameraException] if stopping fails.
  Future<String> stopRecording(int textureId);

  /// Stops real-time capturing and releases device streams.
  ///
  /// This method halts the video capture stream and releases device
  /// resources while preserving the texture allocation.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stop streaming for.
  ///
  /// Returns a [Future] that completes when streaming has stopped.
  ///
  /// Throws a [CameraException] if stopping the stream fails.
  Future<void> stopStreaming(int textureId);

  /// Disposes and unregisters the native texture.
  ///
  /// This method releases all native resources associated with the specified
  /// texture ID, including GPU memory and device handles.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to dispose.
  ///
  /// Returns a [Future] that completes when disposal is finished.
  ///
  /// Throws a [CameraException] if disposal fails.
  Future<void> dispose(int textureId);

  /// Retrieves supported V4L2 hardware controls for a camera node.
  Future<List<Map<String, dynamic>>> getSupportedControls(String node);

  /// Sets a V4L2 hardware control value.
  Future<bool> setControl({
    required String node,
    required int controlId,
    required int value,
  });

  /// Sets C++ SIMD frame rotation and horizontal mirroring.
  Future<void> setRotationAndMirror({
    required int textureId,
    required int rotation,
    required bool mirror,
  });

  /// Broadcast stream for system udev camera hot-plug events (add/remove).
  Stream<Map<String, dynamic>> get deviceEventsStream;

  /// Retrieves performance metrics for a specific active stream.
  Future<Map<String, dynamic>> getPerformanceMetrics(int textureId);

  /// Saves the last [durationSeconds] from the in-memory RAM pre-roll buffer to disk.
  Future<String> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required int durationSeconds,
  });

  /// Broadcast stream for real-time motion detection events.
  Stream<Map<String, dynamic>> get motionEventsStream;

  Future<void> startMotionDetection({required int textureId, required int threshold});
  Future<void> stopMotionDetection({required int textureId});

  Future<bool> startVirtualCamera({required int textureId, required String deviceNode});
  Future<void> stopVirtualCamera({required int textureId});

  Future<void> setWatermarkConfig({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  });

  Future<void> setDigitalZoom({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  });

  Future<void> setCameraAssistOverlays({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  });

  Future<void> setNightVision({required int textureId, required bool enable});
  Future<void> setChromaKey({required int textureId, required bool enable});
  Future<void> setFisheyeCorrection({required int textureId, required bool enable});
  Future<int> exportDmaBuf({required int textureId, required int bufferIndex});
}
