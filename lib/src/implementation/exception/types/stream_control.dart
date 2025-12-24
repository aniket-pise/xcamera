// File: xcamera/lib/src/implementation/exception/types/stream_control.dart

import 'camera.dart';

/// Exception thrown when stream control operations fail.
///
/// This error occurs when starting or stopping the video stream fails
/// due to device errors, permission issues, or hardware limitations.
class StreamControlException extends CameraException {
  /// Creates a stream control exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to control video stream.' if no message is provided.
  /// The [underlyingException] helps trace the original cause of failure, such as
  /// device errors, permission issues, or hardware limitations.
  const StreamControlException({super.message = 'Failed to control video stream.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('StreamControlException').
  String get runtimeTypeName => 'StreamControlException';
}
