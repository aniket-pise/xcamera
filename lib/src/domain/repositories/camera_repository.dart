// lib/src/domain/repositories/camera_repository.dart

import 'dart:ui';

import 'package:cross_file/cross_file.dart';

import '../../core/errors/camera_exception.dart';
import '../entities/camera_description.dart';
import '../entities/device_connection.dart';
import '../entities/motion_snapshot.dart';
import '../entities/performance_metrics.dart';
import '../entities/camera_image.dart';
import '../entities/v4l2_control.dart';
import '../value_objects/video_format.dart';
import '../value_objects/frame_size.dart';
import '../value_objects/frame_interval.dart';

/// Repository interface definition for performing video capture device
/// management and operations.
///
/// This repository abstracts the underlying platform-specific implementations
/// for device discovery (udev on Linux), V4L2 streaming mechanics, and
/// video capture operations from the application use cases.
///
/// Implementations of this interface are responsible for managing the
/// lifecycle of camera devices, enumerating capabilities, and handling
/// streaming operations.
abstract class CameraRepository {
  /// Resolves descriptions for all video capture devices connected to the
  /// host system.
  ///
  /// This method discovers and enumerates all available video capture devices
  /// (e.g., webcams, capture cards) connected to the system. The returned
  /// list contains detailed information about each device, including its
  /// system node path, driver information, and hardware capabilities.
  Future<List<CameraDescription>> getAvailableCameras();

  /// Resolves the list of supported raw and compressed format properties for
  /// the specified [camera].
  ///
  /// This method queries the camera device for all supported video formats,
  /// including pixel formats, resolutions, and frame rates. The returned
  /// list represents the complete format capabilities of the device.
  ///
  /// The [camera] parameter must be a valid [CameraDescription] obtained
  /// from [getAvailableCameras].
  Future<List<VideoFormat>> getSupportedFormats(CameraDescription camera);

  /// Enumerates the discrete, stepwise, or continuous resolution frames
  /// supported by a given format.
  ///
  /// This method queries the device for all supported frame sizes for the
  /// specified pixel format. The returned sizes may be discrete values,
  /// continuous ranges, or stepwise ranges depending on the device's
  /// capabilities.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path of the target camera device
  ///   (e.g., `/dev/video0`).
  /// - [pixelFormatBitmask]: The FourCC format specifier code.
  /// - [deepScan]: If enabled, executes supplementary queries on system
  ///   subsystems for additional information. Defaults to `false`.
  ///
  /// Returns a list of [FrameSize] objects describing the supported
  /// resolutions for the specified format.
  Future<List<FrameSize>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
    bool deepScan = false,
  });

  /// Enumerates frame intervals and frame rate boundaries for a specific
  /// resolution.
  ///
  /// This method queries the device for all supported frame intervals
  /// (frame rates) for the specified pixel format and frame size
  /// combination. The returned intervals may be discrete values,
  /// continuous ranges, or stepwise ranges.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path of the target camera device.
  /// - [pixelFormatBitmask]: The FourCC format specifier code.
  /// - [frameSize]: The target dimensions of the video stream.
  ///
  /// Returns a list of [FrameInterval] objects describing the supported
  /// timing capabilities for the specified resolution and format.
  Future<List<FrameInterval>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required Size frameSize,
  });

  /// Retrieves all supported hardware controls for the specified [deviceNode].
  ///
  /// This method queries the V4L2 device for all available controls such as
  /// brightness, contrast, exposure, focus, white balance, and other
  /// camera parameters.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path of the target camera device.
  ///
  /// Returns a list of [V4L2Control] objects describing all available
  /// hardware controls.
  ///
  /// Throws a [CameraException] if the control query fails.
  Future<List<V4L2Control>> getSupportedControls(String deviceNode);

  /// Registers and configures a GPU-accelerated frame rendering texture on
  /// the host window system.
  ///
  /// This method initializes the camera device and creates a texture that
  /// can be used by the rendering system to display camera frames with
  /// GPU acceleration.
  ///
  /// Parameters:
  /// - [camera]: The camera description obtained from [getAvailableCameras].
  ///
  /// Returns a [Future] completing with the unique registered texture ID
  /// that can be used for subsequent streaming operations.
  Future<int> initialize(CameraDescription camera);

  /// Releases and unregisters native resources allocated for the given
  /// [textureId].
  ///
  /// This method cleans up all resources associated with the specified
  /// texture, including GPU memory and native buffers. The texture ID
  /// becomes invalid after this call.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  Future<void> dispose(int textureId);

  /// Spawns background polling loops and streaming structures for the
  /// camera device.
  ///
  /// This method starts the video capture stream using the specified
  /// parameters. The streaming continues in the background until
  /// [stopStreaming] is called.
  ///
  /// Parameters:
  /// - [textureId]: The target texture registered with the GUI thread.
  /// - [node]: The path to the camera device file descriptor.
  /// - [width]: The desired stream frame width in pixels.
  /// - [height]: The desired stream frame height in pixels.
  /// - [pixelFormat]: The target FourCC pixel format code.
  Future<void> startStreaming({
    required int textureId,
    required String node,
    required int width,
    required int height,
    required int pixelFormat,
  });

  /// Halts the background capture thread loop associated with the specified
  /// [textureId].
  ///
  /// This method stops the video capture stream and releases any resources
  /// associated with the streaming thread. The texture remains valid for
  /// future streaming sessions.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  Future<void> stopStreaming(int textureId);

  /// Temporarily suspends the camera preview updates.
  ///
  /// This method pauses the rendering of camera frames to the texture
  /// without stopping the underlying capture stream. The preview can be
  /// resumed later with [resumePreview].
  ///
  /// This is useful for scenarios where the preview needs to be temporarily
  /// hidden or when resources need to be conserved while keeping the
  /// capture stream active.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Throws a [CameraUnknownException] if the texture ID is not valid.
  Future<void> pausePreview(int textureId);

  /// Resumes the camera preview updates after a pause.
  ///
  /// This method resumes rendering camera frames to the texture after a
  /// previous call to [pausePreview]. The capture stream continues
  /// running during the pause, so preview updates resume immediately.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Throws a [CameraUnknownException] if the texture ID is not valid.
  Future<void> resumePreview(int textureId);

  /// Starts streaming raw camera frames.
  ///
  /// This method is used to start streaming raw camera frames from the
  /// camera. The frames are then sent to the application through the
  /// event channel.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Throws a [CameraUnknownException] if the texture ID is not valid.
  Future<void> startImageStream(int textureId);

  /// Stops streaming raw camera frames.
  ///
  /// This method is used to stop streaming raw camera frames from the
  /// camera. The frames are then stopped from being sent to the application
  /// through the event channel.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Throws a [CameraUnknownException] if the texture ID is not valid.
  Future<void> stopImageStream(int textureId);

  /// Returns a stream of raw camera frames for a specific texture ID.
  ///
  /// This method provides a broadcast stream of raw [CameraImage] objects
  /// for real-time processing, computer vision, or custom encoding.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Returns a [Stream] of [CameraImage] objects containing raw pixel data.
  Stream<CameraImage> imageStream(int textureId);

  /// Captures a snapshot photo from the current texture frame buffer.
  ///
  /// This method captures the current frame from the video stream and
  /// encodes it as a PNG image.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Returns a cross-platform [XFile] object pointing to the encoded
  /// PNG image file.
  Future<XFile> takePicture(int textureId);

  /// Starts recording H.264 video to a file.
  ///
  /// This method begins encoding and saving the video stream to a file
  /// using the H.264 codec. Recording continues until [stopRecording]
  /// is called.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  /// - [enableAudio]: Whether to capture and encode audio from the microphone.
  Future<void> startRecording(int textureId, {bool enableAudio = true});

  /// Pauses the active H.264 video recording.
  ///
  /// This method temporarily suspends the video recording without
  /// finalizing the output file. Recording can be resumed later with
  /// [resumeRecording].
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  Future<void> pauseRecording(int textureId);

  /// Resumes the paused H.264 video recording.
  ///
  /// This method resumes a previously paused video recording session.
  /// The recording continues from where it was paused.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  Future<void> resumeRecording(int textureId);

  /// Stops the active H.264 video recording and returns the recorded file path.
  ///
  /// This method finalizes and stops the ongoing video recording session.
  /// The output file is closed, the session is terminated, and the file
  /// becomes accessible and playable after this call.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Returns a [Future] that completes with the file path of the recorded
  /// video when the recording has been successfully stopped and finalized.
  Future<String> stopRecording(int textureId);

  /// Saves pre-incident video footage from RAM to an MP4 file at [outputPath].
  ///
  /// This method retrieves the last [duration] seconds of video from the
  /// circular buffer and saves it as an MP4 file. This is useful for
  /// security cameras, dashcams, or sports replay applications.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  /// - [outputPath]: The destination file path for the saved video.
  /// - [duration]: The duration of video to save.
  ///
  /// Returns a cross-platform [XFile] object pointing to the saved video file.
  ///
  /// Throws a [CameraException] if the save operation fails.
  Future<XFile> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required Duration duration,
  });

  /// Sets a hardware control value by control ID for the specified [deviceNode].
  ///
  /// This method adjusts camera parameters such as brightness, contrast,
  /// exposure, or focus by setting the specified control to the given value.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path of the target camera device.
  /// - [controlId]: The V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
  /// - [value]: The value to set for the control.
  ///
  /// Returns true if the control was successfully set, false otherwise.
  ///
  /// Throws a [CameraException] if the control operation fails.
  Future<bool> setControl({
    required String deviceNode,
    required int controlId,
    required int value,
  });

  /// Sets C++ SIMD frame rotation and horizontal mirroring for a texture stream.
  ///
  /// This method applies rotation and mirroring transformations to the
  /// video stream using SIMD-optimized C++ code for performance.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// - [textureId]: The target texture ID obtained from [initialize].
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
  /// threshold. Motion snapshots will be emitted through [motionSnapshots].
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  /// - [threshold]: The sensitivity threshold (0-255). Defaults to 25.
  ///
  /// Throws a [CameraException] if motion detection fails to start.
  Future<void> startMotionDetection({
    required int textureId,
    int threshold = 25,
  });

  /// Stops motion detection on the specified camera stream.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Throws a [CameraException] if motion detection fails to stop.
  Future<void> stopMotionDetection({required int textureId});

  /// Broadcast stream for real-time motion detection snapshots.
  ///
  /// This stream emits [MotionSnapshot] objects whenever motion is detected
  /// in the camera stream, providing real-time motion event notifications.
  Stream<MotionSnapshot> get motionSnapshots;

  /// Starts streaming the camera output to a virtual camera device.
  ///
  /// This method sends the camera stream to a v4l2loopback virtual camera
  /// device, making it available to other applications.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  /// - [deviceNode]: The virtual camera device node (e.g., "/dev/video2").
  ///
  /// Returns true if the virtual camera was started successfully.
  ///
  /// Throws a [CameraException] if the virtual camera fails to start.
  Future<bool> startVirtualCamera({
    required int textureId,
    required String deviceNode,
  });

  /// Stops streaming to the virtual camera device.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Throws a [CameraException] if the virtual camera fails to stop.
  Future<void> stopVirtualCamera({required int textureId});

  /// Retrieves live stream metrics for the specified texture ID.
  ///
  /// This method returns real-time performance data including frames per
  /// second (FPS), processing latency in milliseconds, and dropped frame count.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  ///
  /// Returns a [PerformanceMetrics] object containing the live stream metrics.
  ///
  /// Throws a [CameraException] if the metrics query fails.
  Future<PerformanceMetrics> getPerformanceMetrics(int textureId);

  /// Stream of udev Linux kernel camera connection state events.
  ///
  /// This stream emits [DeviceConnection] events whenever a camera device
  /// is connected or disconnected from the system, enabling real-time
  /// hotplug detection.
  Stream<DeviceConnection> get deviceConnections;

  /// Exports a V4L2 buffer as a DMA-BUF file descriptor.
  ///
  /// This method exports a video buffer as a DMA-BUF file descriptor for
  /// zero-copy sharing with other devices or processes.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID obtained from [initialize].
  /// - [bufferIndex]: The index of the V4L2 buffer to export.
  ///
  /// Returns a valid DMA-BUF file descriptor on success, -1 on failure.
  ///
  /// Throws a [CameraException] if the export operation fails.
  Future<int> exportDmaBuf({
    required int textureId,
    required int bufferIndex,
  });

  /// Starts the built-in RTSP server.
  ///
  /// This method launches a built-in RTSP (Real-Time Streaming Protocol)
  /// server that streams the camera feed to network clients. RTSP is a
  /// widely used protocol for streaming video over IP networks, supported
  /// by many media players and surveillance systems.
  ///
  /// The server runs in a background thread and handles multiple client
  /// connections concurrently. The stream is encoded in H.264 format for
  /// optimal compatibility and efficiency.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to stream.
  /// - [port]: The port number for the RTSP server (typically 554 or 8554).
  /// - [path]: The RTSP stream path (e.g., "/live" or "/stream").
  ///
  /// Throws a [CameraException] if the server fails to start due to
  /// port conflicts, resource allocation errors, or system-level issues.
  Future<void> startRtspServer({
    required int textureId,
    required int port,
    required String path,
  });

  /// Stops the built-in RTSP server.
  ///
  /// This method shuts down the active RTSP server for the specified
  /// texture ID. All active client connections are terminated gracefully,
  /// and server resources are released.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID whose RTSP server to stop.
  ///
  /// Throws a [CameraException] if the server fails to stop due to
  /// system-level errors.
  Future<void> stopRtspServer({required int textureId});

  /// Starts the built-in HTTP MJPEG server.
  ///
  /// This method launches a built-in HTTP server that streams the camera
  /// feed as MJPEG (Motion JPEG) to web browser clients. MJPEG streaming
  /// is widely supported by browsers and simple to implement, making it
  /// ideal for web-based viewing applications.
  ///
  /// The server runs in a background thread and serves JPEG images
  /// continuously to connected clients. Each frame is sent as a separate
  /// JPEG image in a multipart HTTP response.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to stream.
  /// - [port]: The port number for the HTTP server (typically 8080).
  /// - [path]: The HTTP endpoint path (e.g., "/stream" or "/mjpeg").
  ///
  /// Throws a [CameraException] if the server fails to start due to
  /// port conflicts, resource allocation errors, or system-level issues.
  Future<void> startHttpMjpegServer({
    required int textureId,
    required int port,
    required String path,
  });

  /// Stops the built-in HTTP MJPEG server.
  ///
  /// This method shuts down the active HTTP MJPEG server for the specified
  /// texture ID. All active client connections are terminated gracefully,
  /// and server resources are released.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID whose MJPEG server to stop.
  ///
  /// Throws a [CameraException] if the server fails to stop due to
  /// system-level errors.
  Future<void> stopHttpMjpegServer({required int textureId});
}
