// File: xcamera/lib/src/implementation/exception/types/stream_initialization.dart

import 'camera.dart';

/// Exception thrown when initializing the video stream fails.
///
/// This error typically occurs when the system cannot start or configure
/// a video streaming session due to invalid format settings, memory allocation
/// issues, device malfunctions, or native platform errors.
class StreamInitializationException extends CameraException {
  /// Creates a stream initialization exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to initialize video stream.' if no message is provided.
  /// The [underlyingException] helps trace the original cause of failure.
  const StreamInitializationException({super.message = 'Failed to initialize video stream.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('StreamInitializationException').
  String get runtimeTypeName => 'StreamInitializationException';
}
