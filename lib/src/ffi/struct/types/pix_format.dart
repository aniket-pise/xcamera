// File Path: xcamera/lib/src/ffi/struct/types/pix_format.dart

import 'dart:ffi';

/// Union representing alternative encoding types used in pixel formats.
///
/// This union stores either a YCbCr (luminance-chrominance) or HSV (hue-saturation-value)
/// encoding identifier, depending on the color encoding method used by the device.
/// The parent structure (`PixFormat`) determines which encoding type is active.
final class EncodingUnion extends Union {
  /// YCbCr encoding type.
  ///
  /// Represents the YCbCr (YUV) color encoding standard, commonly used for digital
  /// video formats. This value corresponds to the `ycbcr_enc` field in the native
  /// `v4l2_pix_format` structure.
  @Uint32()
  external int ycbcrEnc;

  /// HSV encoding type.
  ///
  /// Represents the HSV (Hue, Saturation, Value) color encoding standard,
  /// an alternative color space sometimes supported by certain camera devices.
  /// This corresponds to the `hsv_enc` field in the native structure.
  @Uint32()
  external int hsvEnc;
}

/// Describes the format of a video frame in a V4L2-compatible device.
///
/// This structure mirrors the native `v4l2_pix_format` structure from Video4Linux2 (V4L2)
/// and provides detailed information about a frame’s pixel format, resolution,
/// color encoding, and memory layout. It is used to configure or query the current
/// video format of a capture device.
final class PixFormat extends Struct {
  /// Frame width in pixels.
  ///
  /// Specifies the horizontal size of the captured or output video frame.
  @Uint32()
  external int width;

  /// Frame height in pixels.
  ///
  /// Specifies the vertical size of the captured or output video frame.
  @Uint32()
  external int height;

  /// Pixel format (FOURCC code).
  ///
  /// A 32-bit four-character code that identifies the pixel format
  /// (e.g., `'YUYV'`, `'MJPG'`, `'NV12'`). Corresponds to `pixelformat` in V4L2.
  @Uint32()
  external int pixelformat;

  /// Field order (progressive or interlaced).
  ///
  /// Indicates the field type for video capture, such as progressive,
  /// interlaced top-field-first, or interlaced bottom-field-first.
  @Uint32()
  external int field;

  /// Number of bytes per image line.
  ///
  /// Defines the number of bytes occupied by a single line of pixels.
  /// This value may be larger than `width × bytes_per_pixel` due to padding.
  @Uint32()
  external int bytesperline;

  /// Total image buffer size in bytes.
  ///
  /// Represents the total size of a single image frame in bytes,
  /// including all color components and potential padding.
  @Uint32()
  external int sizeimage;

  /// Colorspace identifier.
  ///
  /// Specifies the color space of the image (e.g., `V4L2_COLORSPACE_SRGB`,
  /// `V4L2_COLORSPACE_REC709`). Determines how color values should be interpreted.
  @Uint32()
  external int colorspace;

  /// Private driver-specific data.
  ///
  /// Used internally by some drivers to store additional format-related information.
  /// Applications should not modify or rely on this field.
  @Uint32()
  external int priv;

  /// Format flags.
  ///
  /// Contains additional flags describing format-specific attributes,
  /// such as `V4L2_PIX_FMT_FLAG_PREMUL_ALPHA` or custom vendor extensions.
  @Uint32()
  external int flags;

  /// Encoding union (YCbCr or HSV).
  ///
  /// Represents the color encoding method associated with this pixel format.
  /// Depending on the device configuration, either the `ycbcrEnc` or `hsvEnc` field
  /// of the `EncodingUnion` will be valid.
  external EncodingUnion encoding;

  /// Quantization range.
  ///
  /// Defines how color values are quantized — for example, full range (0–255)
  /// or limited range (16–235). Maps to `quantization` in V4L2.
  @Uint32()
  external int quantization;

  /// Transfer function.
  ///
  /// Describes the relationship between the scene’s light intensity and
  /// the encoded video signal (e.g., linear, sRGB, Rec. 709 gamma).
  /// Corresponds to the `xfer_func` field in the V4L2 pixel format structure.
  @Uint32()
  external int xferFunc;
}
