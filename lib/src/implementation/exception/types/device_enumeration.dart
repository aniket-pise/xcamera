// File Path: xcamera/lib/src/implementation/exception/types/device_enumeration.dart

import 'camera.dart';

/// Exception thrown when there is an error during the device enumeration process.
///
/// This error occurs when the system cannot find, list, or access available camera devices.
/// It could happen due to misconfigured drivers, faulty devices, or other system-level issues.
class DeviceEnumerationException extends CameraException {
  /// Creates a device enumeration exception with an optional custom [message] and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to enumerate devices.' if no message is provided.
  /// The [underlyingException] represents any previous exception that may have caused the enumeration failure.
  const DeviceEnumerationException({super.message = 'Failed to enumerate devices.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('DeviceEnumerationException')
  String get runtimeTypeName => 'DeviceEnumerationException';
}
