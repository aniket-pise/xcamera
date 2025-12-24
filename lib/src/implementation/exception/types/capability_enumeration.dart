// File Path: xcamera/lib/src/implementation/exception/types/capability_enumeration.dart

import 'camera.dart';

/// Exception thrown when enumerating camera capabilities fails.
///
/// This error typically occurs when the system cannot retrieve or enumerate
/// the capabilities of a camera device due to invalid configuration, device issues,
/// or native errors.
class CapabilityEnumerationException extends CameraException {
  /// Creates a capability enumeration exception with an optional custom [message]
  /// and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to enumerate camera capabilities.' if no message is provided.
  /// The [underlyingException] helps trace the original cause of failure.
  const CapabilityEnumerationException({super.message = 'Failed to enumerate camera capabilities.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('CapabilityEnumerationException')
  String get runtimeTypeName => 'CapabilityEnumerationException';
}
