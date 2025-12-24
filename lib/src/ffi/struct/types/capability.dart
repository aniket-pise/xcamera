// File Path: xcamera/lib/src/ffi/struct/types/capability.dart

import 'dart:ffi';

/// Represents V4L2 device capabilities (mirroring v4l2_capability)
///
/// This structure provides information about a video device's capabilities,
/// including driver information, supported features, and version data.
/// Used for FFI communication with native V4L2 drivers.
final class Capability extends Struct {
  /// Driver name (16-byte fixed size array)
  ///
  /// Contains the name of the driver module (e.g., "uvcvideo").
  /// Null-terminated if shorter than 16 bytes.
  @Array<Uint8>(16)
  external Array<Uint8> driver;

  /// Device name (32-byte fixed size array)
  ///
  /// Contains the name of the video device (e.g., "Integrated Camera").
  /// Null-terminated if shorter than 32 bytes.
  @Array<Uint8>(32)
  external Array<Uint8> card;

  /// Bus information (32-byte fixed size array)
  ///
  /// Contains information about where the device is connected (e.g., "usb-0000:00:14.0-1").
  /// Null-terminated if shorter than 32 bytes.
  @Array<Uint8>(32)
  external Array<Uint8> busInfo;

  /// Driver version (packed format)
  ///
  /// Version number in format: (major << 16) | (minor << 8) | patch
  @Uint32()
  external int version;

  /// Capability flags (V4L2_CAP_* constants)
  ///
  /// Bitmask of supported features:
  /// - V4L2_CAP_VIDEO_CAPTURE (0x00000001)
  /// - V4L2_CAP_STREAMING (0x04000000)
  /// - etc.
  @Uint32()
  external int capabilities;

  /// Device-specific capabilities
  ///
  /// Additional capability flags specific to this device type.
  /// Only valid if V4L2_CAP_DEVICE_CAPS is set in capabilities.
  @Uint32()
  external int deviceCaps;

  /// Reserved space for future expansion (must be zeroed)
  @Array<Uint32>(3)
  external Array<Uint32> reserved;
}
