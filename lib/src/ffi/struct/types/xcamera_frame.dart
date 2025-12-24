// File Path: xcamera/lib/src/ffi/struct/types/camera_frame.dart

import 'dart:ffi';

import 'frame_buffer.dart';

/// Represents a single video frame and its converted ARGB counterpart.
///
/// This structure acts as a unified container for both the raw captured
/// video frame (as received from a V4L2-compatible device) and its
/// ARGB-converted version used for rendering, display, or post-processing.
///
/// By encapsulating both frame buffers in one structure, this class
/// simplifies frame management during capture and conversion operations.
///
/// Mirrors the native C++ `XCamera::Stream::Struct::XCameraFrame` structure.
final class XCameraFrame extends Struct {
  /// The raw captured video frame data.
  ///
  /// Contains the unprocessed frame buffer and its size as received directly
  /// from the video capture device or stream source.
  ///
  /// The format of this buffer depends on the pixel format used by the device
  /// (e.g., YUYV, NV12, MJPEG, etc.).
  external FrameBuffer raw;

  /// The ARGB-converted version of the captured frame.
  ///
  /// Holds the ARGB32 representation of the corresponding raw frame, typically
  /// produced after software-based color conversion for use in display or
  /// image processing.
  ///
  /// This frame is filled after successful format conversion and is suitable
  /// for rendering or further processing operations.
  external FrameBuffer argb;
}
