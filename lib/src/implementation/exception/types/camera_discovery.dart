// File Path: xcamera/lib/src/implementation/exception/types/camera_discovery.dart

import 'camera.dart';

/// Exception thrown on unknown errors during camera discovery.
///
/// This serves as a catch-all for errors that do not fit other specific categories during the discovery phase of the camera.
class CameraDiscoveryException extends CameraException {
  /// Creates a camera discovery exception with an optional custom [message] and an optional [underlyingException].
  ///
  /// Defaults to 'Unknown error during camera discovery.' if no message is provided.
  /// The [underlyingException] is passed to represent any underlying error that caused the discovery failure.
  const CameraDiscoveryException({super.message = 'Unknown error during camera discovery.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('CameraDiscoveryException')
  String get runtimeTypeName => 'CameraDiscoveryException';
}
