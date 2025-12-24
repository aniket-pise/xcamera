// File Path: xcamera/lib/src/ffi/implementation/device/enumerator/enum/status.dart

/// Enumerates all possible status codes for device enumeration operations.
///
/// These values exactly match their native C++ counterparts
/// and are used for FFI communication. Each value represents either:
/// - Successful device enumeration
/// - A specific failure condition during enumeration
enum CameraDeviceEnumeratorStatus {
  /// All requested devices were successfully enumerated
  success,

  /// Invalid parameters were provided
  invalidArguments,

  /// Failed to initialize the udev system context
  udevInitFailed,

  /// Failed to allocate memory for device structures
  memoryAllocationFailed,
}

/// Extension methods for [CameraDeviceEnumeratorStatus] to support native FFI conversions.
extension CameraDeviceEnumeratorStatusExtension on CameraDeviceEnumeratorStatus {
  /// Converts the [CameraDeviceEnumeratorStatus] enum to its corresponding native `int` value.
  ///
  /// These values are defined to match the C++ enum values exactly and are used
  /// when interfacing with native code via FFI.
  int get value {
    switch (this) {
      case CameraDeviceEnumeratorStatus.success:
        return 0x000000;
      case CameraDeviceEnumeratorStatus.invalidArguments:
        return 0x000001;
      case CameraDeviceEnumeratorStatus.udevInitFailed:
        return 0x000002;
      case CameraDeviceEnumeratorStatus.memoryAllocationFailed:
        return 0x000003;
    }
  }

  /// Converts a native integer [value] to its corresponding [CameraDeviceEnumeratorStatus].
  ///
  /// Returns `null` if the value does not match any known status code.
  /// Useful when decoding values received from native C++ code.
  static CameraDeviceEnumeratorStatus? fromValue(int value) {
    switch (value) {
      case 0x000000:
        return CameraDeviceEnumeratorStatus.success;
      case 0x000001:
        return CameraDeviceEnumeratorStatus.invalidArguments;
      case 0x000002:
        return CameraDeviceEnumeratorStatus.udevInitFailed;
      case 0x000003:
        return CameraDeviceEnumeratorStatus.memoryAllocationFailed;
      default:
        return null;
    }
  }

  /// Gets a human-readable error message for the status code.
  ///
  /// Returns a descriptive message explaining the status condition.
  /// For [CameraDeviceEnumeratorStatus.success], returns an empty string.
  String get message {
    switch (this) {
      case CameraDeviceEnumeratorStatus.success:
        return '';
      case CameraDeviceEnumeratorStatus.invalidArguments:
        return 'Invalid arguments provided for device enumeration';
      case CameraDeviceEnumeratorStatus.udevInitFailed:
        return 'Failed to initialize udev system context';
      case CameraDeviceEnumeratorStatus.memoryAllocationFailed:
        return 'Failed to allocate memory for device structures';
    }
  }
}
