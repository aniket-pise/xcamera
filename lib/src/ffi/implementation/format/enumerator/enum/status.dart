// File Path: xcamera/lib/src/ffi/implementation/format/enumerator/enum/status.dart

/// Enumerates all possible status codes for format enumeration operations.
///
/// These values exactly match their native C++ counterparts
/// and are used for FFI communication. Each value represents either:
/// - A successful format enumeration
/// - A specific failure condition during enumeration
enum CameraFormatEnumeratorStatus {
  /// Operation completed successfully.
  success,

  /// One or more null or invalid arguments were provided.
  invalidArguments,

  /// Device does not support required video capabilities.
  invalidCapabilities,

  /// Memory allocation for format descriptors failed.
  formatDescriptorMemoryAllocationFailed,

  /// No valid format descriptors could be enumerated.
  unableToEnumerateFormatDescriptors,

  /// Memory allocation for frame sizes failed.
  frameSizeMemoryAllocationFailed,

  /// No valid frame sizes could be enumerated.
  unableToEnumerateFrameSizes,

  /// Memory allocation for frame intervals failed.
  frameIntervalMemoryAllocationFailed,

  /// No valid frame intervals could be enumerated.
  unableToEnumerateFrameIntervals,
}

/// Extension methods for [CameraFormatEnumeratorStatus] to support native FFI conversions.
extension CameraFormatEnumeratorStatusExtension on CameraFormatEnumeratorStatus {
  /// Converts the [CameraFormatEnumeratorStatus] enum to its corresponding native `int` value.
  ///
  /// These values are defined to match the C++ enum values exactly and are used
  /// when interfacing with native code via FFI.
  int get value {
    switch (this) {
      case CameraFormatEnumeratorStatus.success:
        return 0x000000;
      case CameraFormatEnumeratorStatus.invalidArguments:
        return 0x000001;
      case CameraFormatEnumeratorStatus.invalidCapabilities:
        return 0x000002;
      case CameraFormatEnumeratorStatus.formatDescriptorMemoryAllocationFailed:
        return 0x000003;
      case CameraFormatEnumeratorStatus.unableToEnumerateFormatDescriptors:
        return 0x000004;
      case CameraFormatEnumeratorStatus.frameSizeMemoryAllocationFailed:
        return 0x000005;
      case CameraFormatEnumeratorStatus.unableToEnumerateFrameSizes:
        return 0x000006;
      case CameraFormatEnumeratorStatus.frameIntervalMemoryAllocationFailed:
        return 0x000007;
      case CameraFormatEnumeratorStatus.unableToEnumerateFrameIntervals:
        return 0x000008;
    }
  }

  /// Converts a native integer [value] to its corresponding [CameraFormatEnumeratorStatus].
  ///
  /// Returns `null` if the value does not match any known status code.
  /// Useful when decoding values received from native C++ code.
  static CameraFormatEnumeratorStatus? fromValue(int value) {
    for (final status in CameraFormatEnumeratorStatus.values) {
      if (status.value == value) {
        return status;
      }
    }
    return null;
  }

  /// Gets a human-readable error message for the status code.
  ///
  /// Returns a descriptive message explaining the status condition.
  /// For [CameraFormatEnumeratorStatus.success], returns an empty string.
  String get message {
    switch (this) {
      case CameraFormatEnumeratorStatus.success:
        return '';
      case CameraFormatEnumeratorStatus.invalidArguments:
        return 'Invalid arguments provided for format enumeration';
      case CameraFormatEnumeratorStatus.invalidCapabilities:
        return 'Device lacks required video capabilities';
      case CameraFormatEnumeratorStatus.formatDescriptorMemoryAllocationFailed:
        return 'Failed to allocate memory for format descriptors';
      case CameraFormatEnumeratorStatus.unableToEnumerateFormatDescriptors:
        return 'No valid format descriptors could be enumerated';
      case CameraFormatEnumeratorStatus.frameSizeMemoryAllocationFailed:
        return 'Failed to allocate memory for frame sizes';
      case CameraFormatEnumeratorStatus.unableToEnumerateFrameSizes:
        return 'No valid frame sizes could be enumerated';
      case CameraFormatEnumeratorStatus.frameIntervalMemoryAllocationFailed:
        return 'Failed to allocate memory for frame intervals';
      case CameraFormatEnumeratorStatus.unableToEnumerateFrameIntervals:
        return 'No valid frame intervals could be enumerated';
    }
  }
}
