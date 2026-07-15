// lib/src/domain/repositories/camera_repository.dart

import 'dart:ui';

import 'package:cross_file/cross_file.dart';

import '../../core/errors/camera_exception.dart';
import '../entities/camera_description.dart';
import '../entities/camera_image.dart';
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

  /// Returns a stream of raw camera frames for a specific texture ID.
  Stream<CameraImage> imageStream(int textureId);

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
}
