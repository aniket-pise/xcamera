// File Path: xcamera/lib/src/ffi/struct/types/frame_buffer.dart

import 'dart:ffi';

/// Represents a single frame buffer and its associated size.
///
/// This structure serves as a lightweight container for a raw video frame
/// captured from a streaming source. It stores a pointer to the frame’s
/// data region and its total size in bytes.
///
/// Mirrors the native C++ `XCamera::Stream::Struct::FrameBuffer` structure.
final class FrameBuffer extends Struct {
  /// Pointer to the raw frame data.
  ///
  /// This points to the memory region containing the raw video frame data
  /// as captured by the device or streaming source.
  ///
  /// Note: Memory allocation and deallocation are managed by the native code.
  ///       Set to nullptr if no valid data is available.
  external Pointer<Uint8> data;

  /// Size of the frame data in bytes.
  ///
  /// Indicates the total number of bytes occupied by the frame data.
  /// A value of 0 signifies that no frame data is currently present.
  @Uint32()
  external int size;
}
