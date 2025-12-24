// File Path: xcamera/lib/src/ffi/struct/types/frame_size.dart

import 'dart:ffi';

/// Represents a discrete frame size (specific width/height pair).
///
/// This structure describes a single, fixed frame size with a specific width and height.
/// Used for V4L2 devices that support discrete frame sizes (i.e., predefined, non-variable resolutions).
final class FrameSizeDiscrete extends Struct {
  /// Frame width in pixels.
  ///
  /// Specifies the width of the frame in pixels (e.g., 640, 1280, etc.).
  @Uint32()
  external int width;

  /// Frame height in pixels.
  ///
  /// Specifies the height of the frame in pixels (e.g., 480, 720, etc.).
  @Uint32()
  external int height;
}

/// Represents stepwise frame size ranges.
///
/// This structure describes frame size ranges where the width and height can vary within
/// specific minimum and maximum values, and incrementing by a defined step size.
/// Used for V4L2 devices that support stepwise frame size configurations (e.g., resolutions within a given range).
final class FrameSizeStepwise extends Struct {
  /// Minimum supported width.
  ///
  /// Specifies the minimum width that is supported by the video device for this frame size type.
  @Uint32()
  external int minWidth;

  /// Maximum supported width.
  ///
  /// Specifies the maximum width that is supported by the video device for this frame size type.
  @Uint32()
  external int maxWidth;

  /// Width step size.
  ///
  /// Specifies the step size in width that can be incremented or decremented within the supported range.
  @Uint32()
  external int stepWidth;

  /// Minimum supported height.
  ///
  /// Specifies the minimum height that is supported by the video device for this frame size type.
  @Uint32()
  external int minHeight;

  /// Maximum supported height.
  ///
  /// Specifies the maximum height that is supported by the video device for this frame size type.
  @Uint32()
  external int maxHeight;

  /// Height step size.
  ///
  /// Specifies the step size in height that can be incremented or decremented within the supported range.
  @Uint32()
  external int stepHeight;
}

/// Union of different frame size types.
///
/// A union that can hold either discrete or stepwise frame size information,
/// depending on the frame size type specified in the parent `FrameSizeEnum` structure.
final class FrameSizeUnion extends Union {
  /// Discrete size specification.
  ///
  /// This field holds the discrete frame size specification, where width and height are fixed values.
  external FrameSizeDiscrete discrete;

  /// Stepwise size specification.
  ///
  /// This field holds the stepwise frame size specification, where width and height can vary within defined ranges.
  external FrameSizeStepwise stepwise;
}

/// Describes a single frame size option.
///
/// Mirrors the V4L2 `v4l2_frmsizeenum` structure and represents a single frame size option for a specific
/// pixel format, including discrete or stepwise frame sizes. It is used for enumerating supported frame sizes
/// from a video device.
final class FrameSizeEnum extends Struct {
  /// Enumeration index.
  ///
  /// Specifies the index of the frame size option. It is used when enumerating through multiple frame sizes.
  @Uint32()
  external int index;

  /// FOURCC pixel format code.
  ///
  /// Four-character code that identifies the pixel format associated with this frame size option.
  /// For example, 0x56595559 for 'YUYV' format.
  @Uint32()
  external int pixelFormat;

  /// Frame size type.
  ///
  /// Indicates the type of frame size:
  /// - 1 = `V4L2_FRMSIZE_TYPE_DISCRETE`: Fixed frame size with specific width and height.
  /// - 2 = `V4L2_FRMSIZE_TYPE_CONTINUOUS`: Continuous frame size where width and height can vary.
  /// - 3 = `V4L2_FRMSIZE_TYPE_STEPWISE`: Frame size that supports stepwise increments within a range.
  @Uint32()
  external int type;

  /// Frame size values (interpretation depends on the `type` field).
  ///
  /// This union holds either discrete or stepwise frame size information, depending on the `type`.
  external FrameSizeUnion size;

  /// Reserved for future use.
  ///
  /// This field is reserved for future expansion and should be zeroed by the caller.
  @Array<Uint32>(2)
  external Array<Uint32> reserved;
}
