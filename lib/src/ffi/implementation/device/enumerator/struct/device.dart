// File Path: xcamera/lib/src/ffi/implementation/device/enumerator/struct/device.dart

import 'dart:ffi';
import 'package:ffi/ffi.dart';

/// Represents a V4L2 video device with basic identification information
///
/// This struct mirrors the native C struct and is used for FFI communication
/// between Dart and native code. It contains the essential device information
/// needed to identify and access video devices on the system.
final class Device extends Struct {
  /// Device index number (e.g., 0 for /dev/video0)
  ///
  /// This typically corresponds to the number in the device node path.
  /// Must be a non-negative integer.
  @Int32()
  external int index;

  /// Pointer to the device node path (e.g., "/dev/video0")
  ///
  /// This is a null-terminated UTF-8 string containing the full path
  /// to the device file that can be opened for video operations.
  /// Memory is managed by the native code.
  external Pointer<Utf8> node;

  /// Flag indicating if the device is fully initialized and ready
  ///
  /// True if the device is available for use, false if it's still
  /// being initialized or has been disconnected.
  @Bool()
  external bool isInitialized;
}
