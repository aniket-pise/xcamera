// File Path: xcamera/lib/src/ffi/enum/types/buffer_type.dart

/// Enumerates individual V4L2 buffer types as defined by the C API.
///
/// These values exactly match the native `V4L2_BUF_TYPE_*` constants from the
/// Linux V4L2 subsystem and are used for FFI communication with native code.
/// Each value represents a specific buffer type for video and metadata handling.
enum BufferType {
  /// Unknown or unsupported buffer type (fallback).
  unknown,

  /// Video capture buffer
  videoCapture,

  /// Video output buffer
  videoOutput,

  /// Video overlay buffer
  videoOverlay,

  /// VBI capture buffer
  vbiCapture,

  /// VBI output buffer
  vbiOutput,

  /// Sliced VBI capture buffer
  slicedVbiCapture,

  /// Sliced VBI output buffer
  slicedVbiOutput,

  /// Video output overlay buffer
  videoOutputOverlay,

  /// Multi-plane video capture buffer
  videoCaptureMplane,

  /// Multi-plane video output buffer
  videoOutputMplane,

  /// SDR capture buffer
  sdrCapture,

  /// SDR output buffer
  sdrOutput,

  /// Meta capture buffer
  metaCapture,

  /// Meta output buffer
  metaOutput,

  /// Deprecated buffer type, do not use
  private,
}

/// Extension methods for [BufferType] to support native FFI bitmask conversions.
extension BufferTypeExtension on BufferType {
  /// Converts the [BufferType] enum to its corresponding native `int` flag.
  ///
  /// These values are defined to match the `V4L2_BUF_TYPE_*` constants exactly and are used
  /// when interpreting or composing buffer type bitmasks from native code.
  int get value {
    switch (this) {
      case BufferType.unknown:
        return 0xFFFFFFFF;
      case BufferType.videoCapture:
        return 0x00000001;
      case BufferType.videoOutput:
        return 0x00000002;
      case BufferType.videoOverlay:
        return 0x00000003;
      case BufferType.vbiCapture:
        return 0x00000004;
      case BufferType.vbiOutput:
        return 0x00000005;
      case BufferType.slicedVbiCapture:
        return 0x00000006;
      case BufferType.slicedVbiOutput:
        return 0x00000007;
      case BufferType.videoOutputOverlay:
        return 0x00000008;
      case BufferType.videoCaptureMplane:
        return 0x00000009;
      case BufferType.videoOutputMplane:
        return 0x0000000A;
      case BufferType.sdrCapture:
        return 0x0000000B;
      case BufferType.sdrOutput:
        return 0x0000000C;
      case BufferType.metaCapture:
        return 0x0000000D;
      case BufferType.metaOutput:
        return 0x0000000E;
      case BufferType.private:
        return 0x00000080;
    }
  }

  /// Converts a single native [value] to its corresponding [BufferType].
  ///
  /// Returns [BufferType.unknown] if the value does not match any known buffer type.
  static BufferType fromValue(int value) {
    for (final bufferType in BufferType.values) {
      if (bufferType.value == value) {
        return bufferType;
      }
    }
    return BufferType.unknown;
  }
}
