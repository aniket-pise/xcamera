// File Path: xcamera/lib/src/implementation/exception/types/pixel_format_enumeration.dart

import 'camera.dart';

/// Exception thrown when pixel format enumeration fails.
///
/// This error usually occurs when the system is unable to enumerate or fetch
/// supported pixel formats for a video device. It may indicate invalid input,
/// device incompatibility, or native errors during enumeration.
class PixelFormatEnumerationException extends CameraException {
  /// Creates a pixel format enumeration exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to enumerate pixel formats.' if no message is provided.
  /// The [underlyingException] can be used to trace the source error in a chain.
  const PixelFormatEnumerationException({super.message = 'Failed to enumerate pixel formats.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('PixelFormatEnumerationException')
  String get runtimeTypeName => 'PixelFormatEnumerationException';
}
