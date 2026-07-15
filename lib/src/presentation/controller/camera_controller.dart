import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/widgets.dart';

import '../../application/use_cases/dispose_use_case.dart';
import '../../application/use_cases/enumerate_frame_intervals_use_case.dart';
import '../../application/use_cases/enumerate_frame_sizes_use_case.dart';
import '../../application/use_cases/get_supported_formats_use_case.dart';
import '../../application/use_cases/initialize_use_case.dart';
import '../../application/use_cases/pause_recording_use_case.dart';
import '../../application/use_cases/resume_recording_use_case.dart';
import '../../application/use_cases/pause_preview_use_case.dart';
import '../../application/use_cases/resume_preview_use_case.dart';
import '../../application/use_cases/start_image_stream_use_case.dart';
import '../../application/use_cases/stop_image_stream_use_case.dart';
import '../../application/use_cases/get_image_stream_use_case.dart';
import '../../application/use_cases/start_recording_use_case.dart';
import '../../application/use_cases/start_streaming_use_case.dart';
import '../../application/use_cases/stop_recording_use_case.dart';
import '../../application/use_cases/stop_streaming_use_case.dart';
import '../../application/use_cases/take_picture_use_case.dart';
import '../../core/di/service_locator.dart';
import '../../core/errors/camera_exception.dart';
import '../../core/extensions/size_extension.dart';
import '../../domain/entities/camera_description.dart';
import '../../domain/entities/camera_image.dart';
import '../../domain/value_objects/frame_interval.dart';
import '../../domain/value_objects/frame_size.dart';
import '../../domain/value_objects/video_format.dart';

/// Affects the quality level of the video preview and recording.
///
/// The resolution preset determines the target resolution for camera
/// operations. Higher presets provide better image quality but consume
/// more processing power and bandwidth.
enum ResolutionPreset {
  /// 352x288 on iOS, 240p (320x240) on Android.
  ///
  /// Suitable for low-bandwidth applications or when device performance
  /// is a concern.
  low,

  /// 480p (640x480 or 720x480).
  ///
  /// Standard definition resolution, suitable for most basic video
  /// applications and video calls.
  medium,

  /// 720p (1280x720).
  ///
  /// High definition resolution, providing good quality for most
  /// consumer applications.
  high,

  /// 1080p (1920x1080).
  ///
  /// Full high definition resolution, suitable for high-quality video
  /// capture and streaming.
  veryHigh,

  /// 2160p (3840x2160).
  ///
  /// Ultra high definition (4K) resolution, providing the highest
  /// quality for professional or demanding applications. Requires
  /// significant processing power and storage.
  ultraHigh,

  /// The highest resolution available on the device.
  ///
  /// This preset selects the maximum resolution supported by the device
  /// for the current camera and configuration.
  max,
}

/// Extension providing utility methods for [ResolutionPreset] enumeration.
///
/// This extension adds functionality for working with resolution presets,
/// including target size lookup, closest size matching, and metric
/// calculations for megapixels and aspect ratio.
extension ResolutionPresetExtension on ResolutionPreset {
  /// The target resolution for this preset.
  ///
  /// Returns the ideal size that this preset represents based on the
  /// standard resolution definitions. For [ResolutionPreset.max], returns
  /// `null` as the actual size should be resolved dynamically to the
  /// maximum available size on the device.
  ///
  /// The returned size values correspond to:
  /// - [ResolutionPreset.low]: 320x240
  /// - [ResolutionPreset.medium]: 640x480
  /// - [ResolutionPreset.high]: 1280x720
  /// - [ResolutionPreset.veryHigh]: 1920x1080
  /// - [ResolutionPreset.ultraHigh]: 3840x2160
  /// - [ResolutionPreset.max]: `null`
  Size? get targetSize {
    switch (this) {
      case ResolutionPreset.low:
        return const Size(320, 240);
      case ResolutionPreset.medium:
        return const Size(640, 480);
      case ResolutionPreset.high:
        return const Size(1280, 720);
      case ResolutionPreset.veryHigh:
        return const Size(1920, 1080);
      case ResolutionPreset.ultraHigh:
        return const Size(3840, 2160);
      case ResolutionPreset.max:
        return null;
    }
  }

  /// Finds the closest available size to this preset's target.
  ///
  /// This method selects the best matching size from a list of available
  /// camera resolutions based on the preset's target. The matching
  /// algorithm prioritizes sizes that are closest in total pixel count
  /// to the target resolution.
  ///
  /// For [ResolutionPreset.max], returns the largest available size
  /// in the list.
  ///
  /// Parameters:
  /// - [availableSizes]: A list of supported sizes to search through.
  ///
  /// Returns the closest matching [Size] from the available list.
  /// If no sizes are available, returns a default [Size(640, 480)].
  Size findClosestSize(List<Size> availableSizes) {
    if (availableSizes.isEmpty) {
      return const Size(640, 480);
    } else {
      if (this == ResolutionPreset.max) {
        // Find the largest available size by area.
        return availableSizes.reduce((a, b) => a.area > b.area ? a : b);
      } else {
        final Size target = targetSize!;
        // Find the size closest to the target in total pixel difference.
        return availableSizes.reduce((current, next) {
          final double currentDiff = (current.width - target.width).abs() + (current.height - target.height).abs();
          final double nextDiff = (next.width - target.width).abs() + (next.height - target.height).abs();
          return currentDiff < nextDiff ? current : next;
        });
      }
    }
  }

  /// Returns the megapixel count of the preset's target resolution.
  ///
  /// Calculates the total number of pixels in millions for the target
  /// resolution. Returns `0` for [ResolutionPreset.max] since the
  /// actual resolution is device-dependent.
  ///
  /// Example: A 1920x1080 resolution returns approximately 2.07 megapixels.
  double get megapixels {
    final Size? size = targetSize;
    if (size == null) {
      return 0;
    } else {
      return size.area / 1_000_000;
    }
  }

  /// Returns the aspect ratio of the preset's target resolution.
  ///
  /// Calculated as width divided by height. For [ResolutionPreset.max],
  /// returns a default aspect ratio of 16:9 since the actual aspect
  /// ratio is device-dependent.
  ///
  /// Example: A 1920x1080 resolution returns approximately 1.777...
  double get aspectRatio {
    final Size? size = targetSize;
    if (size == null) {
      return 16 / 9;
    } else {
      return size.width / size.height;
    }
  }
}

/// The state of a [CameraController].
///
/// This immutable value object represents the current state of the camera
/// controller, including initialization status, recording state, and any
/// errors that have occurred.
class CameraValue {
  /// Creates a new camera value with the specified state properties.
  ///
  /// All parameters are required and should reflect the current state
  /// of the camera controller.
  const CameraValue({
    this.isInitialized = false,
    this.isRecordingVideo = false,
    this.isRecordingPaused = false,
    this.isStreamingImages = false,
    this.isPreviewPaused = false,
    this.isImageStreaming = false,
    this.errorDescription,
    this.previewSize,
  });

  /// True after [CameraController.initialize] has completed successfully.
  ///
  /// This flag indicates whether the camera controller has been properly
  /// initialized and is ready for operations.
  final bool isInitialized;

  /// True when the camera is actively recording video.
  ///
  /// This flag indicates that a video recording session is in progress.
  final bool isRecordingVideo;

  /// True when the camera is recording video and it is paused.
  ///
  /// This flag indicates that the video recording session has been paused
  /// and can be resumed with [CameraController.resumeVideoRecording].
  final bool isRecordingPaused;

  /// True when the camera is streaming images.
  ///
  /// This flag indicates that the camera is actively streaming frames
  /// to the GPU texture for preview.
  final bool isStreamingImages;

  /// True when the camera preview is paused.
  ///
  /// This flag indicates that the rendering of camera frames to the
  /// texture has been temporarily suspended without stopping the
  /// underlying capture stream. The preview can be resumed with
  /// [CameraController.resumePreview].
  ///
  /// When true, the camera continues capturing frames in the background
  /// but they are not rendered to the texture until [resumePreview] is called.
  final bool isPreviewPaused;

  /// True when the camera is streaming frames to Dart via [startImageStream].
  final bool isImageStreaming;

  /// Description of the error that occurred, if any.
  ///
  /// This field is non-null when the camera controller has encountered
  /// an error and is in an error state. The description provides details
  /// about the nature of the error for debugging or user feedback.
  final String? errorDescription;

  /// The size of the preview in pixels.
  ///
  /// This represents the current preview resolution. The value is set
  /// after successful initialization and reflects the actual frame size.
  final Size? previewSize;

  /// The aspect ratio of the preview size.
  ///
  /// Calculated as width divided by height. Returns 1.0 if the preview
  /// size has not been set.
  double get aspectRatio => previewSize == null ? 1.0 : previewSize!.width / previewSize!.height;

  /// Creates a copy of this [CameraValue] but with the given fields
  /// replaced with the new values.
  ///
  /// This method provides a convenient way to update specific fields
  /// of the immutable camera state while preserving the others.
  ///
  /// Parameters:
  /// - [isInitialized]: The new initialization state.
  /// - [isRecordingVideo]: The new video recording state.
  /// - [isRecordingPaused]: The new recording paused state.
  /// - [isStreamingImages]: The new streaming state.
  /// - [isPreviewPaused]: The new preview paused state.
  /// - [isImageStreaming]: The new image streaming state.
  /// - [errorDescription]: The new error description.
  /// - [previewSize]: The new preview size.
  ///
  /// Returns a new [CameraValue] instance with the specified fields
  /// replaced by the new values. Fields that are not specified retain
  /// their current values.
  CameraValue copyWith({
    bool? isInitialized,
    bool? isRecordingVideo,
    bool? isRecordingPaused,
    bool? isStreamingImages,
    bool? isPreviewPaused,
    bool? isImageStreaming,
    String? errorDescription,
    Size? previewSize,
  }) {
    return CameraValue(
      isInitialized: isInitialized ?? this.isInitialized,
      isRecordingVideo: isRecordingVideo ?? this.isRecordingVideo,
      isRecordingPaused: isRecordingPaused ?? this.isRecordingPaused,
      isStreamingImages: isStreamingImages ?? this.isStreamingImages,
      isPreviewPaused: isPreviewPaused ?? this.isPreviewPaused,
      isImageStreaming: isImageStreaming ?? this.isImageStreaming,
      errorDescription: errorDescription ?? this.errorDescription,
      previewSize: previewSize ?? this.previewSize,
    );
  }
}

/// A controller for managing camera operations, including initialization,
/// streaming, and lifecycle resource disposal using Clean Architecture.
///
/// The [CameraController] serves as the primary interface for application
/// code to interact with camera hardware. It manages the camera lifecycle,
/// stream state, recording sessions, and provides observable state
/// notifications through [ValueNotifier]s.
///
/// This controller follows the Clean Architecture pattern by delegating
/// platform operations to use cases through the repository layer.
class CameraController extends ValueNotifier<CameraValue> {
  /// Description of the camera device this controller manages.
  ///
  /// This is obtained from [availableCameras] and identifies the
  /// specific camera hardware to control.
  final CameraDescription description;

  /// The resolution preset of the camera stream.
  ///
  /// Determines the quality level of the video preview and recording.
  final ResolutionPreset resolutionPreset;

  int? _pixelFormatBitmask;

  /// The active pixel format bitmask of the stream.
  ///
  /// This FourCC value identifies the pixel format being used for
  /// the current camera stream. Set during initialization.
  int? get pixelFormatBitmask => _pixelFormatBitmask;

  Size? _resolution;

  /// The active resolution of the camera stream.
  ///
  /// This represents the width and height in pixels of the current
  /// video stream. Set during initialization.
  Size? get resolution => _resolution;

  int? _frameInterval;

  /// The frame interval in microseconds.
  ///
  /// Represents the time between consecutive frames in the video stream.
  /// Set during initialization.
  int? get frameInterval => _frameInterval;

  int? _fps;

  /// Target frames per second (FPS) of the video stream.
  ///
  /// This value is set during initialization and represents the
  /// requested frame rate for the camera stream.
  int? get fps => _fps;

  int? _textureId;

  /// The registered GPU-accelerated texture ID.
  ///
  /// This ID is used to render the camera stream as a Flutter texture.
  /// Returns `null` if the controller has not been initialized.
  int? get textureId => _textureId;

  final ValueNotifier<bool> _isInitialized = ValueNotifier<bool>(false);

  /// Emits `true` when the camera has been fully initialized.
  ///
  /// The controller must be initialized before starting streaming
  /// or performing other camera operations.
  bool get isInitialized => _isInitialized.value;

  /// Notifier for initialization state updates.
  ///
  /// Use this to listen for changes to the initialization state
  /// without rebuilding the entire widget tree.
  ValueNotifier<bool> get isInitializedNotifier => _isInitialized;

  final ValueNotifier<bool> _isStreaming = ValueNotifier<bool>(false);

  /// Emits `true` when the camera is actively streaming frames.
  ///
  /// Indicates that the camera is capturing and rendering frames
  /// to the GPU texture for preview.
  bool get isStreaming => _isStreaming.value;

  /// Notifier for streaming state updates.
  ///
  /// Use this to listen for changes to the streaming state without
  /// rebuilding the entire widget tree.
  ValueNotifier<bool> get isStreamingNotifier => _isStreaming;

  final ValueNotifier<bool> _isStreamingPaused = ValueNotifier<bool>(true);

  /// Emits `true` when the camera stream is paused or stopped.
  ///
  /// Indicates that the stream is not actively rendering frames to
  /// the texture.
  bool get isStreamingPaused => _isStreamingPaused.value;

  /// Notifier for stream pause and stop state updates.
  ///
  /// Use this to listen for changes to the stream pause state without
  /// rebuilding the entire widget tree.
  ValueNotifier<bool> get isStreamingPausedNotifier => _isStreamingPaused;

  final ValueNotifier<bool> _isPreviewPaused = ValueNotifier<bool>(false);

  /// Emits `true` when the camera preview is paused.
  bool get isPreviewPaused => _isPreviewPaused.value;

  /// Notifier for preview pause state updates.
  ValueNotifier<bool> get isPreviewPausedNotifier => _isPreviewPaused;

  /// Subscription for the image stream.
  StreamSubscription<dynamic>? _imageStreamSubscription;

  final ValueNotifier<bool> _isRecording = ValueNotifier<bool>(false);

  /// Emits `true` when the camera is actively recording H.264 video.
  ///
  /// Indicates that a video recording session is in progress.
  bool get isRecording => _isRecording.value;

  /// Notifier for recording state updates.
  ///
  /// Use this to listen for changes to the recording state without
  /// rebuilding the entire widget tree.
  ValueNotifier<bool> get isRecordingNotifier => _isRecording;

  final ValueNotifier<bool> _isRecordingPaused = ValueNotifier<bool>(false);

  /// Emits `true` when the camera is actively recording video but is paused.
  ///
  /// Indicates that the recording session has been paused and can be
  /// resumed with [resumeVideoRecording].
  bool get isRecordingPaused => _isRecordingPaused.value;

  /// Notifier for recording paused state updates.
  ///
  /// Use this to listen for changes to the recording pause state without
  /// rebuilding the entire widget tree.
  ValueNotifier<bool> get isRecordingPausedNotifier => _isRecordingPaused;

  /// Synchronously constructs a [CameraController].
  ///
  /// The controller requires a valid camera description and resolution
  /// preset.
  ///
  /// Parameters:
  /// - [description]: The target camera device description obtained from
  ///   [availableCameras].
  /// - [resolutionPreset]: Target video preview and recording quality.
  /// - [pixelFormatBitmask]: Optional parameter to specify a particular
  ///   pixel format for the camera stream.
  /// - [resolution]: Optional parameter to set a specific resolution.
  /// - [fps]: Optional parameter to set a specific target frame rate.
  CameraController(
    this.description,
    this.resolutionPreset, {
    this._pixelFormatBitmask,
    this._resolution,
    this._fps,
  }) : super(const CameraValue());

  /// Queries all supported video formats, resolutions, and framerates for the
  /// specified [camera].
  ///
  /// This static method provides a convenient way to retrieve the complete
  /// format capabilities of a camera device without instantiating a
  /// [CameraController]. It's useful for format discovery and selection
  /// before initializing a controller.
  ///
  /// Parameters:
  /// - [camera]: The camera description obtained from [availableCameras].
  ///
  /// Returns a [Future] that completes with a list of [VideoFormat] objects
  /// describing the supported format combinations.
  ///
  /// Throws a [CameraException] if the format query fails due to device
  /// disconnection, driver issues, or other system-level errors.
  static Future<List<VideoFormat>> getSupportedFormats(CameraDescription camera) async {
    // Initialize the service locator for dependency injection.
    initServiceLocator();

    // Execute the use case to retrieve supported formats.
    return sl<GetSupportedFormatsUseCase>()(camera);
  }

  /// Enumerates the supported frame sizes for a given camera device and
  /// pixel format.
  ///
  /// This static method queries the device for all supported resolutions
  /// for the specified pixel format. The returned sizes may be discrete
  /// values, continuous ranges, or stepwise ranges depending on the
  /// device's capabilities.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path of the target camera device
  ///   (e.g., `/dev/video0`).
  /// - [pixelFormatBitmask]: The FourCC format specifier code.
  /// - [deepScan]: If enabled, executes supplementary queries for
  ///   additional information. Defaults to `false`.
  ///
  /// Returns a [Future] that completes with a list of [FrameSize] objects
  /// describing the supported resolutions.
  ///
  /// Throws a [CameraException] if the size enumeration fails.
  static Future<List<FrameSize>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
    bool deepScan = false,
  }) async {
    // Initialize the service locator for dependency injection.
    initServiceLocator();

    // Execute the use case to enumerate frame sizes.
    return sl<EnumerateFrameSizesUseCase>()(
      deviceNode: deviceNode,
      pixelFormatBitmask: pixelFormatBitmask,
      deepScan: deepScan,
    );
  }

  /// Retrieves supported frame intervals (e.g., frame rates) for a specific
  /// resolution and pixel format on a device.
  ///
  /// This static method queries the device for all supported frame intervals
  /// for the specified pixel format and frame size combination. The returned
  /// intervals may be discrete values, continuous ranges, or stepwise ranges.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path of the target camera device.
  /// - [pixelFormatBitmask]: The FourCC format specifier code.
  /// - [frameSize]: The target dimensions of the video stream.
  ///
  /// Returns a [Future] that completes with a list of [FrameInterval] objects
  /// describing the supported timing capabilities.
  ///
  /// Throws a [CameraException] if the interval enumeration fails.
  static Future<List<FrameInterval>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required Size frameSize,
  }) async {
    // Initialize the service locator for dependency injection.
    initServiceLocator();

    // Execute the use case to enumerate frame intervals.
    return sl<EnumerateFrameIntervalsUseCase>()(
      deviceNode: deviceNode,
      pixelFormatBitmask: pixelFormatBitmask,
      frameSize: frameSize,
    );
  }

  /// Initializes the camera, allocating native texture and V4L2 capture resources.
  ///
  /// This method performs the complete camera initialization sequence:
  /// 1. Queries supported formats and selects the appropriate pixel format
  /// 2. Enumerates frame sizes and selects the closest resolution
  /// 3. Resolves the optimal frame rate from available intervals
  /// 4. Registers a native GPU texture for rendering
  ///
  /// The initialization must complete successfully before any streaming or
  /// recording operations can be performed.
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is already initialized
  /// - No supported formats are found for the device
  /// - Any step of the initialization sequence fails
  Future<void> initialize() async {
    // Verify the controller is not already initialized.
    if (_isInitialized.value) {
      throw const CameraUnknownException('Camera controller is already initialized');
    } else {
      // Initialize the service locator for dependency injection.
      initServiceLocator();

      // Step 1: Query supported formats for the camera.
      final List<VideoFormat> formats = (await sl<GetSupportedFormatsUseCase>()(description)).cast<VideoFormat>();

      if (formats.isEmpty) {
        // No formats found - the device may be unsupported or disconnected.
        throw const CameraUnknownException('No supported formats found for device');
      } else {
        // Select the first format matching the requested pixel format, or
        // fall back to the first available format if no match is found.
        final VideoFormat selectedFormat = formats.firstWhere((VideoFormat videoFormat) {
          return _pixelFormatBitmask == null || videoFormat.pixelFormat == _pixelFormatBitmask;
        }, orElse: () => formats.first);

        // Store the selected pixel format bitmask.
        _pixelFormatBitmask ??= selectedFormat.pixelFormat;

        // Step 2: Resolve the camera resolution.
        if (_resolution == null) {
          // Enumerate all supported frame sizes for the selected format.
          final List<FrameSize> sizes = await sl<EnumerateFrameSizesUseCase>()(
            deviceNode: description.node,
            pixelFormatBitmask: _pixelFormatBitmask!,
          );

          // Extract only discrete sizes from the enumeration results.
          final List<Size> discreteSizes = sizes
              .where((FrameSize size) => size.type == FrameSizeType.discrete && size.discrete != null)
              .map((FrameSize size) => size.discrete!)
              .toList();

          // Find the closest matching size to the requested preset.
          _resolution = resolutionPreset.findClosestSize(discreteSizes);
        }

        // Step 3: Resolve the frame rate and frame interval.
        if (_fps == null) {
          // Enumerate frame intervals for the selected resolution.
          final intervals = await sl<EnumerateFrameIntervalsUseCase>()(
            deviceNode: description.node,
            pixelFormatBitmask: _pixelFormatBitmask!,
            frameSize: _resolution!,
          );

          // Use the first available FPS or default to 30 FPS.
          _fps = intervals.isNotEmpty ? (intervals.first.fps ?? 30.0).toInt() : 30;
        }

        // Convert FPS to microseconds per frame.
        _frameInterval = ((1 / _fps!) * 1000000).toInt();

        // Step 4: Initialize the native texture for GPU rendering.
        _textureId = await sl<InitializeUseCase>()(description);

        // Mark the controller as initialized.
        _isInitialized.value = true;

        // Update the camera value with initialization state and preview size.
        value = value.copyWith(
          isInitialized: true,
          previewSize: _resolution,
        );
      }
    }
  }

  /// Starts the V4L2 background capture and presentation loop.
  ///
  /// This method begins the video capture stream, rendering frames to the
  /// GPU texture for preview. The stream continues until [_stopStream] is called.
  Future<void> _startStream() async {
    // Verify the controller is initialized before starting the stream.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized before streaming');
    } else {
      // Only start the stream if it's not already active.
      if (!_isStreaming.value) {
        // Initialize the service locator for dependency injection.
        initServiceLocator();

        // Start the streaming session using the configured parameters.
        await sl<StartStreamingUseCase>()(
          textureId: _textureId!,
          node: description.node,
          width: resolution!.width.toInt(),
          height: resolution!.height.toInt(),
          pixelFormat: pixelFormatBitmask!,
        );

        // Update streaming state flags.
        _isStreaming.value = true;
        _isStreamingPaused.value = false;

        // Update the camera value to reflect streaming state.
        value = value.copyWith(
          isStreamingImages: true,
        );
      } else {
        // Stream is already active, return without action.
        return;
      }
    }
  }

  /// Pauses the camera preview updates.
  ///
  /// This method temporarily suspends the rendering of camera frames to the
  /// texture without stopping the underlying capture stream. The preview can be
  /// resumed later with [resumePreview].
  ///
  /// This is useful for scenarios where the preview needs to be temporarily
  /// hidden, such as when navigating away from the camera screen or when
  /// the application goes into the background.
  ///
  /// Throws a [CameraUnknownException] if the controller is not initialized.
  Future<void> pausePreview() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Only pause if not already paused.
      if (_isPreviewPaused.value) {
        return;
      } else {
        // Initialize the service locator for dependency injection.
        initServiceLocator();

        // Execute the pause preview use case.
        await sl<PausePreviewUseCase>()(_textureId!);

        // Update preview pause state flag.
        _isPreviewPaused.value = true;

        // Update the camera value to reflect paused state.
        value = value.copyWith(
          isPreviewPaused: true,
        );
      }
    }
  }

  /// Resumes the camera preview updates after a pause.
  ///
  /// This method resumes rendering camera frames to the texture after a
  /// previous call to [pausePreview]. The capture stream continues
  /// running during the pause, so preview updates resume immediately.
  ///
  /// Throws a [CameraUnknownException] if the controller is not initialized.
  Future<void> resumePreview() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Only resume if currently paused.
      if (!_isPreviewPaused.value) {
        return;
      } else {
        // Initialize the service locator for dependency injection.
        initServiceLocator();

        // Execute the resume preview use case.
        await sl<ResumePreviewUseCase>()(_textureId!);

        // Update preview pause state flag.
        _isPreviewPaused.value = false;

        // Update the camera value to reflect resumed state.
        value = value.copyWith(
          isPreviewPaused: false,
        );
      }
    }
  }

  /// Starts streaming raw camera frames to a callback handler.
  ///
  /// This method enables real-time frame delivery from the camera. The callback
  /// receives a [CameraImage] object containing the raw pixel data and layout planes.
  ///
  /// The image stream is independent of the preview texture, allowing simultaneous
  /// preview rendering and raw frame processing. This is useful for computer vision,
  /// image analysis, or custom processing needs.
  ///
  /// Only one image stream can be active at a time. Calling this method while
  /// an image stream is already active will throw an exception.
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is not initialized
  /// - An image stream is already active
  Future<void> startImageStream(void Function(CameraImage image) onLatestImageAvailable) async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Verify no image stream is already active.
      if (value.isImageStreaming) {
        throw const CameraUnknownException('A camera image stream is already active');
      } else {
        // Initialize the service locator for dependency injection.
        initServiceLocator();

        // Start the image stream.
        await sl<StartImageStreamUseCase>()(_textureId!);

        // Listen to the image stream and forward frames to the callback.
        _imageStreamSubscription = sl<GetImageStreamUseCase>()(_textureId!).listen((image) {
          onLatestImageAvailable(image);
        });

        // Update the camera value to reflect streaming state.
        value = value.copyWith(
          isImageStreaming: true,
        );
      }
    }
  }

  /// Stops streaming raw camera frames.
  ///
  /// This method stops the image stream and cancels the subscription.
  /// The callback provided in [startImageStream] will no longer be invoked.
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is not initialized
  /// - No image stream is active
  Future<void> stopImageStream() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Verify an image stream is active.
      if (!value.isImageStreaming) {
        throw const CameraUnknownException('No camera image stream is active');
      } else {
        // Cancel the image stream subscription.
        await _imageStreamSubscription?.cancel();

        _imageStreamSubscription = null;

        // Initialize the service locator for dependency injection.
        initServiceLocator();

        // Stop the image stream.
        await sl<StopImageStreamUseCase>()(_textureId!);

        // Update the camera value to reflect stopped state.
        value = value.copyWith(
          isImageStreaming: false,
        );
      }
    }
  }

  /// Captures a still snapshot photo from the camera.
  ///
  /// This method captures the current frame from the video stream and encodes
  /// it as a PNG image. The camera must be streaming before calling this method.
  ///
  /// Returns a cross-platform [XFile] object pointing to the captured PNG image.
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is not initialized
  /// - The stream has not been started
  Future<XFile> takePicture() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized before taking a picture');
    } else {
      // Verify the stream is active.
      if (!_isStreaming.value) {
        throw const CameraUnknownException('You must start the camera stream before taking a picture');
      } else {
        // Initialize the service locator and capture the picture.
        initServiceLocator();

        return sl<TakePictureUseCase>()(_textureId!);
      }
    }
  }

  /// Starts recording an H.264 video to a file.
  ///
  /// This method begins encoding the video stream to an H.264 file.
  /// The recording continues until [stopVideoRecording] is called.
  ///
  /// Parameters:
  /// - [enableAudio]: Whether to capture and encode audio from the microphone.
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is not initialized
  /// - The stream has not been started
  Future<void> startVideoRecording({bool enableAudio = true}) async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized before recording video');
    } else {
      // Verify the stream is active.
      if (!_isStreaming.value) {
        throw const CameraUnknownException('Camera stream must be active to record video');
      } else {
        // Only start recording if not already recording.
        if (_isRecording.value) {
          return;
        } else {
          // Initialize the service locator and start recording.
          initServiceLocator();

          await sl<StartRecordingUseCase>()(_textureId!, enableAudio: enableAudio);

          // Update recording state flags.
          _isRecording.value = true;
          _isRecordingPaused.value = false;

          // Update the camera value to reflect recording state.
          value = value.copyWith(
            isRecordingVideo: true,
            isRecordingPaused: false,
          );
        }
      }
    }
  }

  /// Pauses the active video recording session.
  ///
  /// This method temporarily suspends the video recording without
  /// finalizing the output file. The recording can be resumed with
  /// [resumeVideoRecording].
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is not initialized
  /// - No recording is in progress
  Future<void> pauseVideoRecording() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Verify a recording is in progress.
      if (!_isRecording.value) {
        throw const CameraUnknownException('Not recording video');
      } else {
        // Only pause if not already paused.
        if (_isRecordingPaused.value) {
          return;
        } else {
          // Initialize the service locator and pause recording.
          initServiceLocator();

          await sl<PauseRecordingUseCase>()(_textureId!);

          // Update recording pause state.
          _isRecordingPaused.value = true;

          // Update the camera value to reflect paused state.
          value = value.copyWith(
            isRecordingPaused: true,
          );
        }
      }
    }
  }

  /// Resumes a paused video recording session.
  ///
  /// This method resumes a previously paused video recording session.
  /// The recording continues from where it was paused.
  ///
  /// Throws a [CameraUnknownException] if the controller is not initialized.
  Future<void> resumeVideoRecording() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Only resume if recording is paused.
      if (!_isRecording.value || !_isRecordingPaused.value) {
        return;
      } else {
        // Initialize the service locator and resume recording.
        initServiceLocator();

        await sl<ResumeRecordingUseCase>()(_textureId!);

        // Update recording pause state.
        _isRecordingPaused.value = false;

        // Update the camera value to reflect resumed state.
        value = value.copyWith(
          isRecordingPaused: false,
        );
      }
    }
  }

  /// Stops the active video recording session and returns the recorded file.
  ///
  /// This method finalizes the video recording, closes the output file,
  /// and returns the file path as an [XFile] object.
  ///
  /// Returns a cross-platform [XFile] object pointing to the recorded video file.
  ///
  /// Throws a [CameraUnknownException] if:
  /// - The controller is not initialized
  /// - No recording is in progress
  Future<XFile> stopVideoRecording() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Verify a recording is in progress.
      if (!_isRecording.value) {
        throw const CameraUnknownException('Not recording video');
      } else {
        // Initialize the service locator and stop recording.
        initServiceLocator();

        final String path = await sl<StopRecordingUseCase>()(_textureId!);

        // Reset recording state flags.
        _isRecording.value = false;
        _isRecordingPaused.value = false;

        // Update the camera value to reflect stopped state.
        value = value.copyWith(
          isRecordingVideo: false,
          isRecordingPaused: false,
        );

        // Return the recorded video file.
        return XFile(path);
      }
    }
  }

  /// Stops the background capture loop.
  ///
  /// This method halts the video capture stream and releases device resources
  /// while preserving the texture allocation for future streaming sessions.
  ///
  /// Throws a [CameraUnknownException] if the controller is not initialized.
  Future<void> _stopStream() async {
    // Verify the controller is initialized.
    if (!_isInitialized.value) {
      throw const CameraUnknownException('Camera controller must be initialized');
    } else {
      // Only stop the stream if it's currently active.
      if (_isStreaming.value) {
        // Initialize the service locator and stop streaming.
        initServiceLocator();

        await sl<StopStreamingUseCase>()(_textureId!);

        // Update streaming state flags.
        _isStreaming.value = false;
        _isStreamingPaused.value = true;

        // Update the camera value to reflect stopped state.
        value = value.copyWith(
          isStreamingImages: false,
        );
      } else {
        // Stream is already stopped, return without action.
        return;
      }
    }
  }

  /// Disposes the camera controller and releases all resources.
  ///
  /// This method performs a complete cleanup of the camera controller,
  /// stopping any active streams or recordings, disposing the texture,
  /// and releasing all state notifiers.
  ///
  /// The controller should not be used after calling this method.
  @override
  Future<void> dispose() async {
    // Cancel image stream subscription if active.
    if (value.isImageStreaming) {
      await _imageStreamSubscription?.cancel();
      _imageStreamSubscription = null;
    }

    // Stop recording if active.
    if (_isRecording.value) await stopVideoRecording();

    // Stop streaming if active.
    if (_isStreaming.value) await _stopStream();

    // Dispose the texture if it exists.
    if (_textureId != null) {
      initServiceLocator();

      await sl<DisposeUseCase>()(_textureId!);

      _textureId = null;
    }

    // Reset all state flags.
    _isInitialized.value = false;
    _isStreaming.value = false;
    _isStreamingPaused.value = true;
    _isRecording.value = false;
    _isRecordingPaused.value = false;
    _isPreviewPaused.value = false;

    // Reset the camera value.
    value = value.copyWith(
      isInitialized: false,
      isRecordingVideo: false,
      isRecordingPaused: false,
      isStreamingImages: false,
      isPreviewPaused: false,
      isImageStreaming: false,
    );

    // Dispose all state notifiers.
    _isInitialized.dispose();
    _isStreaming.dispose();
    _isStreamingPaused.dispose();
    _isRecording.dispose();
    _isRecordingPaused.dispose();
    _isPreviewPaused.dispose();

    // Call superclass dispose.
    super.dispose();
  }
}

/// Package-private extension to allow [CameraPreview] to start and stop
/// the camera stream.
///
/// This extension exposes internal stream control methods to the
/// [CameraPreview] widget while keeping them private to the package.
/// It provides controlled access to the camera controller's streaming
/// functionality without exposing it to external consumers.
extension CameraControllerPrivate on CameraController {
  /// Starts the camera stream.
  ///
  /// This method delegates to the private [_startStream] method to begin
  /// the video capture and presentation loop for the camera preview.
  ///
  /// Returns a [Future] that completes when the stream has been started.
  ///
  /// Throws a [CameraException] if the stream fails to start.
  Future<void> startStream() => _startStream();

  /// Stops the camera stream.
  ///
  /// This method delegates to the private [_stopStream] method to halt
  /// the video capture and presentation loop for the camera preview.
  ///
  /// Returns a [Future] that completes when the stream has been stopped.
  ///
  /// Throws a [CameraException] if the stream fails to stop.
  Future<void> stopStream() => _stopStream();
}
