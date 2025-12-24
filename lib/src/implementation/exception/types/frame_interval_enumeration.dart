// File Path: xcamera/lib/src/implementation/exception/types/frame_interval_enumeration.dart
import 'camera.dart';

/// Exception thrown when frame interval enumeration fails.
///
/// This error indicates failure to retrieve supported frame rates (intervals)
/// for a specific resolution and pixel format. Common causes include invalid
/// resolution combinations or device limitations.
class FrameIntervalEnumerationException extends CameraException {
  /// Creates a frame interval exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to enumerate frame intervals.' if no message is provided.
  /// The [underlyingException] can be used to trace the source error in a chain.
  const FrameIntervalEnumerationException({super.message = 'Failed to enumerate frame intervals.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('FrameIntervalEnumerationException')
  String get runtimeTypeName => 'FrameIntervalEnumerationException';
}
