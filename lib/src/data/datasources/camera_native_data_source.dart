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

  /// Retrieves supported V4L2 hardware controls for a camera node.
  ///
  /// This method queries the platform for all available hardware controls
  /// such as brightness, contrast, exposure, focus, and white balance.
  ///
  /// Parameters:
  /// - [node]: The system file path to the camera device.
  ///
  /// Returns a [Future] that completes with a list of maps, each containing
  /// raw V4L2 control data from the platform.
  ///
  /// Throws a [CameraException] if the control query fails.
  Future<List<Map<String, dynamic>>> getSupportedControls(String node);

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

  /// A stream of raw camera frames from the native side.
  ///
  /// This stream emits raw image data from the platform as maps containing
  /// frame metadata and pixel data.
  Stream<Map<dynamic, dynamic>> get imageStream;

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

  /// Saves the last [durationSeconds] from the in-memory RAM pre-roll
  /// buffer to disk.
  ///
  /// This method retrieves the specified duration of video from the
  /// circular buffer and saves it as an MP4 file.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to save pre-roll for.
  /// - [outputPath]: The destination file path for the saved video.
  /// - [durationSeconds]: The duration of video to save in seconds.
  ///
  /// Returns a [Future] that completes with the path to the saved file.
  ///
  /// Throws a [CameraException] if the save operation fails.
  Future<String> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required int durationSeconds,
  });

  /// Sets a V4L2 hardware control value.
  ///
  /// This method adjusts camera parameters such as brightness, contrast,
  /// exposure, or focus by setting the specified control to the given value.
  ///
  /// Parameters:
  /// - [node]: The system file path to the camera device.
  /// - [controlId]: The V4L2 control identifier.
  /// - [value]: The value to set for the control.
  ///
  /// Returns a [Future] that completes with true if the control was
  /// successfully set, false otherwise.
  ///
  /// Throws a [CameraException] if the control operation fails.
  Future<bool> setControl({
    required String node,
    required int controlId,
    required int value,
  });

  /// Sets C++ SIMD frame rotation and horizontal mirroring.
  ///
  /// This method applies rotation and mirroring transformations to the
  /// video stream using SIMD-optimized C++ code for performance.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to apply transformation to.
  /// - [rotation]: The rotation angle in degrees (0, 90, 180, 270).
  /// - [mirror]: Whether to mirror the image horizontally.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setRotationAndMirror({
    required int textureId,
    required int rotation,
    required bool mirror,
  });

  /// Sets the digital zoom parameters for the video stream.
  ///
  /// This method applies digital zoom and panning to the video stream,
  /// effectively cropping and scaling the image.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to apply digital zoom to.
  /// - [zoom]: The zoom factor (1.0 = no zoom, >1.0 = zoom in).
  /// - [panX]: Horizontal pan offset (0.0 = center, -1.0 = left, 1.0 = right).
  /// - [panY]: Vertical pan offset (0.0 = center, -1.0 = top, 1.0 = bottom).
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setDigitalZoom({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  });

  /// Sets the watermark configuration for the video stream.
  ///
  /// This method overlays text and/or timestamp information on the video
  /// stream for branding or logging purposes.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to set watermark for.
  /// - [text]: The watermark text to overlay.
  /// - [enableTimestamp]: Whether to overlay the current timestamp.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setWatermarkConfig({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  });

  /// Configures camera assist overlays for the video stream.
  ///
  /// This method enables or disables focus peaking and zebra stripe overlays
  /// to assist with manual focus and exposure adjustment.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to configure overlays for.
  /// - [focusPeaking]: Whether to enable focus peaking overlay.
  /// - [zebraStripes]: Whether to enable zebra stripes overlay.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setCameraAssistOverlays({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  });

  /// Enables or disables night vision mode.
  ///
  /// This method applies image processing to enhance visibility in low-light
  /// conditions.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to set night vision for.
  /// - [enable]: Whether to enable night vision mode.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setNightVision({
    required int textureId,
    required bool enable,
  });

  /// Enables or disables chroma key (green screen) mode.
  ///
  /// This method applies green screen processing to the video stream,
  /// removing the background color for compositing.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to set chroma key for.
  /// - [enable]: Whether to enable chroma key mode.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setChromaKey({
    required int textureId,
    required bool enable,
  });

  /// Enables or disables fisheye correction.
  ///
  /// This method applies lens distortion correction to remove fisheye
  /// effects from wide-angle lenses.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to set fisheye correction for.
  /// - [enable]: Whether to enable fisheye correction.
  ///
  /// Throws a [CameraException] if the operation fails.
  Future<void> setFisheyeCorrection({
    required int textureId,
    required bool enable,
  });

  /// Starts motion detection on the specified camera stream.
  ///
  /// This method enables motion detection with the specified sensitivity
  /// threshold. Motion events will be emitted through [motionEventsStream].
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to start motion detection for.
  /// - [threshold]: The sensitivity threshold (0-255).
  ///
  /// Throws a [CameraException] if motion detection fails to start.
  Future<void> startMotionDetection({
    required int textureId,
    required int threshold,
  });

  /// Stops motion detection on the specified camera stream.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stop motion detection for.
  ///
  /// Throws a [CameraException] if motion detection fails to stop.
  Future<void> stopMotionDetection({required int textureId});

  /// Broadcast stream for real-time motion detection events.
  ///
  /// This stream emits raw motion detection data from the platform as maps
  /// containing motion scores, timestamps, and frame metadata.
  Stream<Map<String, dynamic>> get motionEventsStream;

  /// Starts streaming the camera output to a virtual camera device.
  ///
  /// This method sends the camera stream to a v4l2loopback virtual camera
  /// device, making it available to other applications.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stream to the virtual camera.
  /// - [deviceNode]: The virtual camera device node (e.g., "/dev/video2").
  ///
  /// Returns a [Future] that completes with true if the virtual camera
  /// was started successfully, false otherwise.
  ///
  /// Throws a [CameraException] if the virtual camera fails to start.
  Future<bool> startVirtualCamera({
    required int textureId,
    required String deviceNode,
  });

  /// Stops streaming to the virtual camera device.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stop virtual camera streaming for.
  ///
  /// Throws a [CameraException] if the virtual camera fails to stop.
  Future<void> stopVirtualCamera({required int textureId});

  /// Retrieves performance metrics for a specific active stream.
  ///
  /// This method returns raw performance data from the platform including
  /// frames per second, latency, bitrate, and dropped frames.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to retrieve metrics for.
  ///
  /// Returns a [Future] that completes with a map containing performance
  /// metrics data.
  ///
  /// Throws a [CameraException] if the metrics query fails.
  Future<Map<String, dynamic>> getPerformanceMetrics(int textureId);

  /// Broadcast stream for system udev camera hot-plug events (add/remove).
  ///
  /// This stream emits raw device connection events from the udev subsystem,
  /// containing device node paths and action types.
  Stream<Map<String, dynamic>> get deviceEventsStream;

  /// Exports a V4L2 buffer as a DMA-BUF file descriptor.
  ///
  /// This method exports a video buffer as a DMA-BUF file descriptor for
  /// zero-copy sharing with other devices or processes.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to export the buffer from.
  /// - [bufferIndex]: The index of the V4L2 buffer to export.
  ///
  /// Returns a [Future] that completes with a valid DMA-BUF file descriptor
  /// on success, -1 on failure.
  ///
  /// Throws a [CameraException] if the export operation fails.
  Future<int> exportDmaBuf({required int textureId, required int bufferIndex});

  /// Starts an RTSP streaming server for the camera stream.
  ///
  /// This method launches an RTSP server that streams the camera feed
  /// to network clients using the Real-Time Streaming Protocol.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stream.
  /// - [port]: The port number for the RTSP server (default: 8554).
  /// - [path]: The RTSP stream path (e.g., "/live").
  ///
  /// Throws a [CameraException] if the server fails to start.
  Future<void> startRtspServer(int textureId, int port, String path);

  /// Stops the active RTSP streaming server.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID whose RTSP server to stop.
  ///
  /// Throws a [CameraException] if the server fails to stop.
  Future<void> stopRtspServer(int textureId);

  /// Starts an HTTP MJPEG streaming server for the camera stream.
  ///
  /// This method launches an HTTP server that streams the camera feed
  /// as MJPEG (Motion JPEG) to web browser clients.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID to stream.
  /// - [port]: The port number for the HTTP server (default: 8080).
  /// - [path]: The HTTP endpoint path (e.g., "/stream").
  ///
  /// Throws a [CameraException] if the server fails to start.
  Future<void> startHttpMjpegServer(int textureId, int port, String path);

  /// Stops the active HTTP MJPEG streaming server.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID whose MJPEG server to stop.
  ///
  /// Throws a [CameraException] if the server fails to stop.
  Future<void> stopHttpMjpegServer(int textureId);
}
