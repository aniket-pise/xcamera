// File Path: xcamera/lib/src/ffi/struct/types/frame_interval.dart

import 'dart:ffi';

import 'fraction.dart';

/// Describes stepwise frame intervals (min, max, step).
///
/// This structure is used to represent frame intervals that follow a stepwise pattern.
/// It defines a minimum, maximum, and step size for intervals, which allows for continuous
/// frame rates between the minimum and maximum values. This is useful when the device supports
/// a range of frame intervals with specific steps, such as 1/30, 1/60, 1/90, etc.
final class FrameIntervalStepwise extends Struct {
  /// Minimum frame interval (as a fraction).
  ///
  /// The smallest possible frame interval, typically expressed as a fraction (e.g., 1/30).
  external Fraction min;

  /// Maximum frame interval (as a fraction).
  ///
  /// The largest possible frame interval in the stepwise range, expressed as a fraction (e.g., 1/10).
  external Fraction max;

  /// Step size between intervals (as a fraction).
  ///
  /// The step size between consecutive frame intervals, allowing for incremental frame rates
  /// (e.g., 1/30, 1/60, 1/90 with a step of 1/30).
  external Fraction step;
}

/// Union representing different types of frame intervals.
///
/// This union can hold either a discrete frame interval or a stepwise frame interval, depending on
/// the interval type. The type field in the parent structure (FrameIntervalEnum) determines which
/// type of interval is stored here.
final class FrameIntervalUnion extends Union {
  /// Discrete frame interval (a single specific value).
  ///
  /// This field holds a single frame interval value (e.g., 1/30), used for discrete intervals.
  external Fraction discrete;

  /// Stepwise frame intervals (range with step).
  ///
  /// This field holds a `FrameIntervalStepwise` structure, representing a range of intervals with
  /// a step between them, used for stepwise intervals.
  external FrameIntervalStepwise stepwise;
}

/// Describes a single frame interval option for a specific format/resolution.
///
/// This structure mirrors the V4L2 v4l2_frmivalenum structure and represents a specific frame
/// interval option (such as 1/30, 1/60) for a given pixel format and resolution. The interval
/// can be discrete, continuous, or stepwise, and the corresponding data is stored in a union.
/// This class is used for FFI communication with native V4L2 drivers.
final class FrameIntervalEnum extends Struct {
  /// Enumeration index for this interval.
  ///
  /// An index identifying this specific frame interval option. Used for querying multiple
  /// intervals available for a given resolution and format.
  @Uint32()
  external int index;

  /// FOURCC pixel format code (e.g., 0x56595559 for 'YUYV').
  ///
  /// A unique code representing the pixel format for this frame interval (e.g., YUYV, MJPEG).
  @Uint32()
  external int pixelFormat;

  /// Frame width in pixels that this interval applies to.
  ///
  /// The width of the video frames that this interval applies to (e.g., 640, 1280).
  @Uint32()
  external int width;

  /// Frame height in pixels that this interval applies to.
  ///
  /// The height of the video frames that this interval applies to (e.g., 480, 720).
  @Uint32()
  external int height;

  /// Interval type:
  ///   - V4L2_FRMIVAL_TYPE_DISCRETE = 1
  ///   - V4L2_FRMIVAL_TYPE_CONTINUOUS = 2
  ///   - V4L2_FRMIVAL_TYPE_STEPWISE = 3
  ///
  /// This field specifies the type of frame interval:
  /// - Discrete intervals (specific values like 1/30, 1/60).
  /// - Continuous intervals (any value in the range).
  /// - Stepwise intervals (a range of values with a specific step size).
  @Uint32()
  external int type;

  /// Union containing the interval values (usage depends on the type).
  ///
  /// This field holds the actual interval data. The union can contain either a discrete value
  /// or a range with steps, depending on the `type` field.
  external FrameIntervalUnion interval;

  /// Reserved space for future expansion.
  ///
  /// This reserved space ensures compatibility with future versions of the V4L2 API.
  /// It should be left zeroed.
  @Array<Uint32>(2)
  external Array<Uint32> reserved;
}
