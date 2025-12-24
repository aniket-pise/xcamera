// File Path: xcamera/lib/src/implementation/exception/types/native_library_load.dart

import 'camera.dart';

/// Exception thrown when the native camera library fails to load.
///
/// This typically occurs when the required native camera library cannot be loaded from the device's filesystem.
/// This may be caused by missing files, permission issues, or incompatible system configurations.
class NativeLibraryLoadException extends CameraException {
  /// Creates a native library load exception with an optional custom [message] and an optional [underlyingException].
  ///
  /// Defaults to 'Failed to load the native camera library.' if no message is provided.
  /// The [underlyingException] is passed to represent the error that caused the library load failure.
  const NativeLibraryLoadException({super.message = 'Failed to load the native camera library.', super.underlyingException});

  @override
  /// Returns the simple type name for error identification
  /// without library prefixes ('NativeLibraryLoadException')
  String get runtimeTypeName => 'NativeLibraryLoadException';
}
