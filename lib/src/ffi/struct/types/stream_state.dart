// File Path: xcamera/lib/src/ffi/struct/types/stream_state.dart

import 'dart:ffi';

import 'frame_buffer.dart';
import 'pix_format.dart';

/// Represents the current state and configuration of the video streaming session.
///
/// The `StreamState` structure maintains the active buffer set, frame format, and
/// streaming status of a video capture session. It acts as a control container
/// used by the streaming subsystem to manage buffer allocation, frame access,
/// and data flow between the video device and processing layers.
///
/// Mirrors the native C++ `XCamera::Stream::Struct::State` structure exactly.
final class StreamState extends Struct {
  /// Pointer to an array of frame buffers used for streaming.
  ///
  /// Each element in the array represents a frame buffer allocated for video
  /// capture. These buffers are typically memory-mapped or user-allocated and
  /// used cyclically during continuous video streaming.
  ///
  /// Note: The number of valid entries in this array is defined by [bufferCount].
  ///       Memory allocation and deallocation are handled externally.
  external Pointer<FrameBuffer> buffers;

  /// Number of allocated frame buffers.
  ///
  /// Indicates the total number of available frame buffers for the active
  /// streaming session. A value of 0 means no buffers are currently allocated.
  @Uint32()
  external int bufferCount;

  /// Describes the pixel format and dimensions of the captured frames.
  ///
  /// Holds metadata such as width, height, and pixel format (FourCC code)
  /// for the active video stream, based on the V4L2 (Video4Linux2) format
  /// configuration used by the capture device.
  external PixFormat format;

  /// Indicates whether video streaming is currently active.
  ///
  /// This flag reflects the operational state of the streaming process:
  /// - `true`: Streaming is active and frames are being captured.
  /// - `false`: Streaming is stopped or paused.
  @Bool()
  external bool streaming;
}
