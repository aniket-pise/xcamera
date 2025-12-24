// File Path: xcamera/lib/src/implementation/exception/types/memory_allocation.dart

import 'camera.dart';

/// Exception thrown when camera operations fail due to memory allocation errors.
///
/// This error typically occurs when the system cannot allocate the required memory buffers
/// for camera operations like frame capture, format enumeration, or device initialization.
class MemoryAllocationException extends CameraException {
  /// Creates a memory allocation exception with an optional custom [message] and an optional [underlyingException].
  ///
  /// If no message is provided, it defaults to 'Memory allocation failed.'.
  /// The [underlyingException] is passed to the parent exception to represent the cause of this error.
  const MemoryAllocationException({super.message = 'Memory allocation failed.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('MemoryAllocationException')
  String get runtimeTypeName => 'MemoryAllocationException';
}
