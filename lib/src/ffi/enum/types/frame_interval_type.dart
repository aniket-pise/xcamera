// File Path: xcamera/lib/src/ffi/enum/types/frame_interval_type.dart

/// Enumerates all possible types of frame intervals for V4L2.
/// These values exactly match their native C++ counterparts
/// and are used for FFI communication. Each value represents:
/// - A discrete frame interval
/// - A continuous frame interval
/// - A stepwise frame interval
/// - An unknown interval type (fallback for invalid native values)
enum FrameIntervalType {
  /// Discrete frame interval
  discrete,

  /// Continuous frame interval
  continuous,

  /// Stepwise frame interval
  stepwise,

  /// Unknown frame interval type
  ///
  /// Used when the native value doesn't match any known frame interval type.
  /// This ensures type safety when handling values from native code.
  unknown,
}

/// Extension methods for [FrameIntervalType] to support native FFI conversions.
extension FrameIntervalTypesExtension on FrameIntervalType {
  /// Converts the [FrameIntervalType] enum to its corresponding native `int` value.
  ///
  /// These values are defined to match the C++ enum values exactly and are used
  /// when interfacing with native code via FFI.
  int get value {
    switch (this) {
      case FrameIntervalType.discrete:
        return 1;
      case FrameIntervalType.continuous:
        return 2;
      case FrameIntervalType.stepwise:
        return 3;
      case FrameIntervalType.unknown:
        return 0;
    }
  }

  /// Converts a native integer [value] to its corresponding [FrameIntervalType].
  ///
  /// This method provides a safe conversion from native integer values
  /// to Dart enum values, with [FrameIntervalType.unknown] as fallback.
  static FrameIntervalType fromValue(int value) {
    switch (value) {
      case 1:
        return FrameIntervalType.discrete;
      case 2:
        return FrameIntervalType.continuous;
      case 3:
        return FrameIntervalType.stepwise;
      default:
        return FrameIntervalType.unknown;
    }
  }
}
