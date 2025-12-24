// File Path: xcamera/lib/src/implementation/exception/types/frame_size_enumeration.dart

import 'camera.dart';

/// Exception thrown when frame size enumeration fails.
///
/// This error occurs when the system cannot retrieve supported frame sizes
/// for a given pixel format. Potential causes include:
/// - Invalid or unsupported pixel format
/// - Device capability limitations
/// - Memory allocation failures
/// - Native API errors
class FrameSizeEnumerationException extends CameraException {
  /// Creates a frame size enumeration exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to enumerate frame sizes.' if no message is provided.
  /// The [underlyingException] can be used to trace the original error.
  const FrameSizeEnumerationException({super.message = 'Failed to enumerate frame sizes.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('FrameSizeEnumerationException')
  String get runtimeTypeName => 'FrameSizeEnumerationException';
}
