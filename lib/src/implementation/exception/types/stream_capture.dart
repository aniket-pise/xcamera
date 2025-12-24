// File: xcamera/lib/src/implementation/exception/types/stream_capture.dart

import 'camera.dart';

/// Exception thrown when frame capture fails.
///
/// This error occurs when the system cannot capture a frame from the
/// video stream due to timeouts, buffer errors, or device disconnections.
class StreamCaptureException extends CameraException {
  /// Creates a stream capture exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to capture frame from video stream.' if no message is provided.
  /// The [underlyingException] helps trace the original cause of failure, such as
  /// timeouts, buffer errors, or device disconnections.
  const StreamCaptureException({super.message = 'Failed to capture frame from video stream.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('StreamCaptureException').
  String get runtimeTypeName => 'StreamCaptureException';
}
