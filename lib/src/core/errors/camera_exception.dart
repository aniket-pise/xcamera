// lib/src/core/errors/camera_exception.dart

/// Base exception class representing errors encountered during camera operations.
///
/// All camera-related exceptions extend this sealed class, which provides a
/// consistent interface for error handling across the camera system. The
/// [message] field contains a user-friendly explanation of the failure.
sealed class CameraException implements Exception {
  /// User-friendly message explaining the cause of the failure.
  ///
  /// This message is intended for display to end users and should be phrased
  /// in clear, non-technical language when possible.
  final String message;

  /// Creates a [CameraException] instance with the specified error message.
  ///
  /// The [message] parameter is required and should provide a clear explanation
  /// of the error condition.
  const CameraException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Exception thrown when the system fails to enumerate camera devices, formats,
/// or resolutions.
///
/// This exception typically occurs during device discovery operations when the
/// underlying platform API returns an error or when no compatible devices are
/// found. Common causes include driver issues, disconnected hardware, or
/// unsupported device configurations.
class CameraEnumerationException extends CameraException {
  /// Creates a [CameraEnumerationException] instance with the specified error
  /// message.
  ///
  /// The [message] should describe the enumeration failure and may include
  /// relevant diagnostic information.
  const CameraEnumerationException(super.message);
}

/// Exception thrown when the application lacks required system permissions to
/// open video devices.
///
/// This exception indicates that the application has not been granted the
/// necessary operating system permissions to access camera hardware. On
/// platforms that require runtime permission requests, this exception is
/// typically thrown when permission checks fail before attempting to open
/// a device.
class CameraPermissionException extends CameraException {
  /// Creates a [CameraPermissionException] instance with the specified error
  /// message.
  ///
  /// The [message] should indicate which permissions are missing and may
  /// provide guidance on how to request them.
  const CameraPermissionException(super.message);
}

/// Exception thrown for unidentified or unexpected camera errors.
///
/// This exception serves as a catch-all for camera-related errors that do not
/// fall into more specific exception categories. It indicates an unexpected
/// condition that may require further investigation or may be caused by
/// platform-specific issues not covered by other exception types.
class CameraUnknownException extends CameraException {
  /// Creates a [CameraUnknownException] instance with the specified error
  /// message.
  ///
  /// The [message] should describe the unexpected error and may include
  /// platform error codes or diagnostic details to aid in debugging.
  const CameraUnknownException(super.message);
}
