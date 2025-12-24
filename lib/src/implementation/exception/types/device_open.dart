// File Path: xcamera/lib/src/implementation/exception/types/device_open.dart

import 'camera.dart';

/// Exception thrown when there is an error opening a camera device.
///
/// This typically happens when a specific device cannot be opened, either because it's already in use,
/// the required permissions are missing, or the device has become unavailable.
class DeviceOpenException extends CameraException {
  /// Creates a device open exception with an optional custom [message] and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to open the device.' if no message is provided.
  /// The [underlyingException] represents any prior exception that led to the device opening failure.
  const DeviceOpenException({super.message = 'Failed to open the device.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('DeviceOpenException')
  String get runtimeTypeName => 'DeviceOpenException';
}
