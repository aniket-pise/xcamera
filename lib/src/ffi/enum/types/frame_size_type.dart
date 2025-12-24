// File Path: xcamera/lib/src/ffi/enum/types/frame_size_type.dart

/// Enumerates all possible types of frame sizes for V4L2.
/// These values exactly match their native C++ counterparts
/// and are used for FFI communication. Each value represents:
/// - A discrete frame size
/// - A continuous frame size
/// - A stepwise frame size
/// - An unknown size type (fallback for invalid native values)
enum FrameSizeType {
  /// Discrete frame size
  discrete,

  /// Continuous frame size
  continuous,

  /// Stepwise frame size
  stepwise,

  /// Unknown frame size type
  ///
  /// Used when the native value doesn't match any known frame size type.
  /// This ensures type safety when handling values from native code.
  unknown,
}

/// Extension methods for [FrameSizeType] to support native FFI conversions.
extension FrameSizeTypesExtension on FrameSizeType {
  /// Converts the [FrameSizeType] enum to its corresponding native `int` value.
  ///
  /// These values are defined to match the C++ enum values exactly and are used
  /// when interfacing with native code via FFI.
  int get value {
    switch (this) {
      case FrameSizeType.discrete:
        return 1;
      case FrameSizeType.continuous:
        return 2;
      case FrameSizeType.stepwise:
        return 3;
      case FrameSizeType.unknown:
        return 0;
    }
  }

  /// Converts a native integer [value] to its corresponding [FrameSizeType].
  ///
  /// This method provides a safe conversion from native integer values
  /// to Dart enum values, with [FrameSizeType.unknown] as fallback.
  static FrameSizeType fromValue(int value) {
    switch (value) {
      case 1:
        return FrameSizeType.discrete;
      case 2:
        return FrameSizeType.continuous;
      case 3:
        return FrameSizeType.stepwise;
      default:
        return FrameSizeType.unknown;
    }
  }
}
