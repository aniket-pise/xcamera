// File Path: xcamera/lib/src/ffi/implementation/device/controller/enum/status.dart

/// Enumerates all possible status codes for camera device controller operations.
///
/// These values exactly match their native C++ counterparts
/// and are used for FFI communication. Each value represents either:
/// - A successful controller operation
/// - A specific failure condition
enum CameraDeviceControllerStatus {
  /// The controller operation completed successfully
  success,

  /// Invalid arguments were provided to the controller
  invalidArguments,

  /// The device query for capabilities failed
  queryCapabilityFailed,
}

/// Extension methods for [CameraDeviceControllerStatus] to support native FFI conversions.
extension CameraDeviceControllerStatusExtension on CameraDeviceControllerStatus {
  /// Converts the [CameraDeviceControllerStatus] enum to its corresponding native `int` value.
  ///
  /// These values are defined to match the C++ enum values exactly and are used
  /// when interfacing with native code via FFI.
  int get value {
    switch (this) {
      case CameraDeviceControllerStatus.success:
        return 0x000000;
      case CameraDeviceControllerStatus.invalidArguments:
        return 0x000001;
      case CameraDeviceControllerStatus.queryCapabilityFailed:
        return 0x000002;
    }
  }

  /// Converts a native integer [value] to its corresponding [CameraDeviceControllerStatus].
  ///
  /// Returns `null` if the value does not match any known status code.
  /// Useful when decoding values received from native C++ code.
  static CameraDeviceControllerStatus? fromValue(int value) {
    switch (value) {
      case 0x000000:
        return CameraDeviceControllerStatus.success;
      case 0x000001:
        return CameraDeviceControllerStatus.invalidArguments;
      case 0x000002:
        return CameraDeviceControllerStatus.queryCapabilityFailed;
      default:
        return null;
    }
  }

  /// Gets a human-readable error message for the status code.
  ///
  /// Returns a descriptive message explaining the status condition.
  /// For [CameraDeviceControllerStatus.success], returns an empty string.
  String get message {
    switch (this) {
      case CameraDeviceControllerStatus.success:
        return '';
      case CameraDeviceControllerStatus.invalidArguments:
        return 'Invalid arguments provided to device controller';
      case CameraDeviceControllerStatus.queryCapabilityFailed:
        return 'Failed to query device capabilities';
    }
  }
}
