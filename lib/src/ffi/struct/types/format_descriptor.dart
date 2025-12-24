// File Path: xcamera/lib/src/ffi/struct/types/format_descriptor.dart

import 'dart:ffi';

/// Describes a single supported video format.
///
/// Mirrors the V4L2 `v4l2_fmtdesc` structure for FFI communication with native V4L2 drivers.
/// Provides information about a supported video format, including its properties and flags.
final class FormatDescriptor extends Struct {
  /// Enumeration index of this format.
  ///
  /// Index used for iterating through different formats supported by the device.
  @Uint32()
  external int index;

  /// Buffer type (e.g., V4L2_BUF_TYPE_VIDEO_CAPTURE).
  ///
  /// Specifies the type of buffer associated with this format, such as video capture or output.
  @Uint32()
  external int type;

  /// Format flags bitmap.
  ///
  /// Flags indicating additional properties of the format:
  /// - V4L2_FMT_FLAG_COMPRESSED (0x0001): Format is compressed.
  /// - V4L2_FMT_FLAG_EMULATED (0x0002): Format is emulated by the driver.
  @Uint32()
  external int flags;

  /// Human-readable format description (32-byte fixed size).
  ///
  /// Null-terminated string that describes the video format (e.g., "YUYV 4:2:2").
  /// Useful for debugging and user-facing applications.
  @Array<Uint8>(32)
  external Array<Uint8> description;

  /// FOURCC pixel format code.
  ///
  /// Four-character code representing the pixel format (e.g., 0x56595559 for 'YUYV').
  /// This is typically used for format identification in video processing.
  @Uint32()
  external int pixelformat;

  /// Media bus code (for sub-devices).
  ///
  /// Used in V4L2 subdevices to indicate specific bus types; 0 typically used for regular devices.
  /// Subdevices may use different codes to identify the media interface.
  @Uint32()
  external int mBusCode;

  /// Reserved space for future expansion.
  ///
  /// This field must be zeroed and should not be modified. It is reserved for future use and
  /// may be ignored by the current API.
  @Array<Uint32>(3)
  external Array<Uint32> reserved;
}
