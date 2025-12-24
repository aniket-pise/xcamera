// File Path: xcamera/lib/src/ffi/implementation/stream/controller/controller.dart

import 'dart:ffi';

import 'package:xcamera/src/ffi/struct/struct.dart';

export 'enum/status.dart';

/// Native function signature for initializing the camera stream controller.
///
/// This function initializes the streaming pipeline for the specified
/// video device and prepares internal buffers for frame capture operations.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [frame]          - Pointer to the [XCameraFrame] structure used to store frames.
///   - [state]          - Pointer to the [StreamState] structure used to track the stream state.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
///
/// Memory:
///   - The caller must ensure valid memory allocation for both [frame] and [state].
typedef InitNative = Int32 Function(Int32 fileDescriptor, Pointer<XCameraFrame> frame, Pointer<StreamState> state);

/// Dart-compatible wrapper for `InitNative`.
///
/// This function initializes the camera stream controller using
/// the native implementation.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [frame]          - Pointer to the [XCameraFrame] structure used to store frames.
///   - [state]          - Pointer to the [StreamState] structure used to track the stream state.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef InitDart = int Function(int fileDescriptor, Pointer<XCameraFrame> frame, Pointer<StreamState> state);

/// Native function signature for starting the video stream.
///
/// This function enables video streaming on the initialized device,
/// beginning the capture of video frames.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [state]          - Pointer to the [StreamState] representing the stream state.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
typedef StartStreamNative = Int32 Function(Int32 fileDescriptor, Pointer<StreamState> state);

/// Dart-compatible wrapper for `StartStreamNative`.
///
/// This function starts video streaming on the camera device.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [state]          - Pointer to the [StreamState] representing the stream state.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef StartStreamDart = int Function(int fileDescriptor, Pointer<StreamState> state);

/// Native function signature for capturing a single video frame.
///
/// This function captures a single frame from the active stream and
/// writes the result into the provided [XCameraFrame] structure.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [frame]          - Pointer to the [XCameraFrame] that receives the captured data.
///   - [state]          - Pointer to the [StreamState] tracking current stream state.
///   - [timeoutMs]      - Maximum time in milliseconds to wait for a new frame.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates timeout or failure.
///
/// Memory:
///   - [frame] must point to valid memory.
///   - The caller is responsible for managing any allocated frame data.
typedef CaptureFrameNative = Int32 Function(Int32 fileDescriptor, Pointer<XCameraFrame> frame, Pointer<StreamState> state, Int32 timeoutMs);

/// Dart-compatible wrapper for `CaptureFrameNative`.
///
/// This function captures a single frame from the active video stream.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [frame]          - Pointer to the [XCameraFrame] that receives the captured data.
///   - [state]          - Pointer to the [StreamState] tracking current stream state.
///   - [timeoutMs]      - Maximum time in milliseconds to wait for a new frame.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef CaptureFrameDart = int Function(int fileDescriptor, Pointer<XCameraFrame> frame, Pointer<StreamState> state, int timeoutMs);

/// Native function signature for stopping the active video stream.
///
/// This function stops the ongoing video stream and releases
/// any associated device buffers.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [state]          - Pointer to the [StreamState] representing current stream state.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
typedef StopStreamNative = Int32 Function(Int32 fileDescriptor, Pointer<StreamState> state);

/// Dart-compatible wrapper for `StopStreamNative`.
///
/// This function stops the ongoing video stream and cleans up
/// active streaming resources.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the video device.
///   - [state]          - Pointer to the [StreamState] representing current stream state.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef StopStreamDart = int Function(int fileDescriptor, Pointer<StreamState> state);

/// Native function signature for disposing stream-related resources.
///
/// This function frees memory allocated for both [XCameraFrame] and [StreamState],
/// ensuring proper cleanup of the streaming session.
///
/// Parameters:
///   - [frame] - Pointer to the [XCameraFrame] to release.
///   - [state] - Pointer to the [StreamState] to release.
///
/// Memory:
///   - After this call, both pointers become invalid and must not be used again.
typedef DisposeNative = Void Function(Pointer<XCameraFrame> frame, Pointer<StreamState> state);

/// Dart-compatible wrapper for `DisposeNative`.
///
/// This function disposes of memory and resources allocated during
/// the camera stream session.
///
/// Parameters:
///   - [frame] - Pointer to the [XCameraFrame] to release.
///   - [state] - Pointer to the [StreamState] to release.
typedef DisposeDart = void Function(Pointer<XCameraFrame> frame, Pointer<StreamState> state);

/// FFI enumerator class for discovering camera format-related information.
///
/// This class exposes native C/C++ functions for:
/// - Enumerating frame intervals, frame sizes, and pixel format descriptors
/// - Managing memory for allocated format-related data structures
///
/// It acts as a bridge between Dart code and V4L2-compatible C/C++ libraries,
/// providing complete lifecycle management for camera format discovery.
///
/// Key Functionalities:
/// - Enumeration:
///   - Frame intervals for specific pixel formats and resolutions
///   - Frame sizes for specific pixel formats
///   - Pixel format descriptors for the device
/// - Memory Management:
///   - Proper release of allocated frame intervals
///   - Proper release of allocated frame sizes
///   - Proper release of allocated format descriptors
///
/// Usage Notes:
/// - All methods are direct bindings to native functions
/// - Intended for use with dynamically loaded V4L2-compatible libraries
/// - Callers must pair enumeration calls with corresponding release calls
/// - Memory release should occur after processing the enumerated data
///
/// Memory Safety:
/// - Each enumerate method allocates native memory that must be released
/// - Corresponding release methods are provided for each data type
/// - Failure to release memory will result in leaks
class CameraStreamController {
  /// Native function to initialize the camera stream controller.
  ///
  /// This method calls the native function to initialize the streaming pipeline
  /// for the specified video device and prepares internal buffers for frame capture operations.
  ///
  /// Parameters:
  ///   - [fileDescriptor] - The file descriptor of the video device.
  ///   - [frame]          - Pointer to the [XCameraFrame] structure used to store frames.
  ///   - [state]          - Pointer to the [StreamState] structure used to track the stream state.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final InitDart initStream;

  /// Native function to start the video stream.
  ///
  /// This method calls the native function to enable video streaming on the initialized device,
  /// beginning the capture of video frames.
  ///
  /// Parameters:
  ///   - [fileDescriptor] - The file descriptor of the video device.
  ///   - [state]          - Pointer to the [StreamState] representing the stream state.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final StartStreamDart startStream;

  /// Native function to capture a single video frame.
  ///
  /// This method calls the native function to capture a single frame from the active stream
  /// and writes the result into the provided [XCameraFrame] structure.
  ///
  /// Parameters:
  ///   - [fileDescriptor] - The file descriptor of the video device.
  ///   - [frame]          - Pointer to the [XCameraFrame] that receives the captured data.
  ///   - [state]          - Pointer to the [StreamState] tracking current stream state.
  ///   - [timeoutMs]      - Maximum time in milliseconds to wait for a new frame.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final CaptureFrameDart captureFrame;

  /// Native function to stop the active video stream.
  ///
  /// This method calls the native function to stop the ongoing video stream and releases
  /// any associated device buffers.
  ///
  /// Parameters:
  ///   - [fileDescriptor] - The file descriptor of the video device.
  ///   - [state]          - Pointer to the [StreamState] representing current stream state.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final StopStreamDart stopStream;

  /// Native function to dispose stream-related resources.
  ///
  /// This method calls the native function to free memory allocated for both [XCameraFrame] and [StreamState],
  /// ensuring proper cleanup of the streaming session.
  ///
  /// Parameters:
  ///   - [frame] - Pointer to the [XCameraFrame] to release.
  ///   - [state]       - Pointer to the [StreamState] to release.
  final DisposeDart dispose;

  /// Private constructor for dependency injection.
  ///
  /// This constructor is used to instantiate the `CameraStreamController` class
  /// with the provided functions for:
  /// - Initializing the camera stream controller
  /// - Starting and stopping the video stream
  /// - Capturing frames from the active stream
  /// - Disposing of stream-related resources
  ///
  /// Parameters:
  ///   - [initStream]    - Function to initialize the streaming pipeline
  ///   - [startStream]   - Function to start video streaming
  ///   - [captureFrame]  - Function to capture single video frames
  ///   - [stopStream]    - Function to stop video streaming
  ///   - [dispose]       - Function to dispose of streaming resources
  ///
  /// Usage:
  ///   - Should only be used internally by the factory constructor
  ///   - All parameters are required to ensure complete functionality
  CameraStreamController._({required this.initStream, required this.startStream, required this.captureFrame, required this.stopStream, required this.dispose});

  /// Factory constructor to create a configured `CameraStreamController` instance.
  ///
  /// This method binds the Dart functions to their corresponding native C/C++
  /// functions in the dynamic library.
  ///
  /// Parameters:
  ///   - [library] - The [DynamicLibrary] instance containing the native camera functions.
  ///
  /// Returns:
  ///   - A configured [CameraStreamController] ready for use.
  factory CameraStreamController.fromLibrary(DynamicLibrary library) {
    return CameraStreamController._(
      initStream: library.lookupFunction<InitNative, InitDart>('xcamera_stream_controller_init'),
      startStream: library.lookupFunction<StartStreamNative, StartStreamDart>('xcamera_stream_controller_start_stream'),
      captureFrame: library.lookupFunction<CaptureFrameNative, CaptureFrameDart>('xcamera_stream_controller_capture_frame'),
      stopStream: library.lookupFunction<StopStreamNative, StopStreamDart>('xcamera_stream_controller_stop_stream'),
      dispose: library.lookupFunction<DisposeNative, DisposeDart>('xcamera_stream_controller_dispose'),
    );
  }
}
