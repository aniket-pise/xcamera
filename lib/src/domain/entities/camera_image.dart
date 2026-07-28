// lib/src/domain/entities/camera_image.dart

import 'dart:typed_data';

/// The group of image formats supported by the camera.
///
/// This enum categorizes the different pixel formats that camera images
/// can be delivered in. Each format represents a different way of storing
/// pixel data, with varying color spaces, bit depths, and memory layouts.
enum ImageFormatGroup {
  /// 32-bit BGRA format.
  ///
  /// Each pixel is stored as 4 bytes: Blue, Green, Red, Alpha.
  /// This is a common format for GPU rendering and display.
  bgra8888,

  /// Planar YUV 420 format.
  ///
  /// The image is stored in three separate planes: Y, U, and V.
  /// The U and V planes are subsampled at half the resolution of the
  /// Y plane, providing good compression with acceptable quality.
  yuv420,

  /// JPEG format.
  ///
  /// The image is delivered as a compressed JPEG data stream.
  /// This format is suitable for storage and transmission but requires
  /// decoding for pixel-level access.
  jpeg,

  /// Unknown format.
  ///
  /// Used when the image format cannot be determined or is not recognized.
  unknown,
}

/// Description of the format of a [CameraImage].
///
/// This class encapsulates both the high-level format group and the
/// raw platform-specific format identifier for a camera image.
class ImageFormat {
  /// The image format group.
  ///
  /// This categorizes the image format into one of the known groups
  /// such as BGRA, YUV420, or JPEG.
  final ImageFormatGroup group;

  /// The raw platform-specific format identifier.
  ///
  /// This is the native format identifier used by the underlying
  /// platform (e.g., V4L2 pixel format codes on Linux).
  final dynamic raw;

  /// Creates an [ImageFormat] instance.
  ///
  /// Parameters:
  /// - [group]: The format group classification.
  /// - [raw]: The platform-specific format identifier. Optional.
  const ImageFormat(this.group, {this.raw});
}

/// A single plane of a [CameraImage].
///
/// Many image formats, particularly YUV formats, are stored in multiple
/// planes where each plane represents a component of the image data.
/// For RGB formats, there is typically a single plane containing all
/// pixel data.
class Plane {
  /// The bytes of the plane.
  ///
  /// This contains the raw pixel data for this plane. The layout of
  /// this data is determined by the image format.
  final Uint8List bytes;

  /// The number of bytes per row.
  ///
  /// This is the stride of the plane, which may be larger than the
  /// actual row width due to memory alignment requirements.
  final int bytesPerRow;

  /// The number of bytes per pixel.
  ///
  /// This is optional and may be null if not applicable to the plane
  /// or if the format is not known. For planar formats like YUV420,
  /// this may be null for the U and V planes.
  final int? bytesPerPixel;

  /// The width of the plane in pixels.
  ///
  /// This is optional and may be null if not applicable to the plane.
  /// For subsampled planes in YUV formats, this may be smaller than
  /// the image width.
  final int? width;

  /// The height of the plane in pixels.
  ///
  /// This is optional and may be null if not applicable to the plane.
  /// For subsampled planes in YUV formats, this may be smaller than
  /// the image height.
  final int? height;

  /// Creates a [Plane] instance.
  ///
  /// Parameters:
  /// - [bytes]: The raw pixel data bytes.
  /// - [bytesPerRow]: The stride in bytes per row.
  /// - [bytesPerPixel]: Optional bytes per pixel value.
  /// - [width]: Optional plane width in pixels.
  /// - [height]: Optional plane height in pixels.
  const Plane({
    required this.bytes,
    required this.bytesPerRow,
    this.bytesPerPixel,
    this.width,
    this.height,
  });
}

/// A single image frame buffer from the camera.
///
/// This class represents a complete captured image frame, including
/// its dimensions, format, and pixel data organized into planes.
///
/// The image data is typically delivered from the native platform
/// and can be used for processing, display, or encoding.
class CameraImage {
  /// Width of the image in pixels.
  ///
  /// This is the full width of the captured frame.
  final int width;

  /// Height of the image in pixels.
  ///
  /// This is the full height of the captured frame.
  final int height;

  /// Format of the image.
  ///
  /// This describes the pixel format of the image data, which
  /// determines how the plane data should be interpreted.
  final ImageFormat format;

  /// The image planes.
  ///
  /// This list contains one or more planes depending on the image
  /// format. RGB formats typically have one plane, while YUV formats
  /// typically have three planes (Y, U, V).
  final List<Plane> planes;

  /// Hardware kernel monotonic timestamp in microseconds.
  ///
  /// This timestamp is captured from the kernel when the frame was
  /// received, providing a precise time reference for the frame.
  /// Useful for synchronization and performance tracking.
  final int? monotonicTimestampUs;

  /// Native C memory buffer pointer address for zero-copy FFI processing.
  ///
  /// This provides direct access to the underlying native buffer for
  /// zero-copy processing with libraries like OpenCV or TFLite.
  /// The address should be used with caution and proper memory management.
  final int? nativeBufferAddress;

  /// Creates a [CameraImage] instance.
  ///
  /// Parameters:
  /// - [width]: The image width in pixels.
  /// - [height]: The image height in pixels.
  /// - [format]: The image format description.
  /// - [planes]: The image planes containing pixel data.
  /// - [monotonicTimestampUs]: Optional kernel timestamp in microseconds.
  /// - [nativeBufferAddress]: Optional native buffer pointer address.
  const CameraImage({
    required this.width,
    required this.height,
    required this.format,
    required this.planes,
    this.monotonicTimestampUs,
    this.nativeBufferAddress,
  });

  /// Creates a [CameraImage] from a map received from the native side.
  ///
  /// This factory constructor parses the raw platform data structure
  /// and constructs a [CameraImage] instance with the appropriate
  /// format, plane data, and metadata.
  ///
  /// Parameters:
  /// - [json]: The raw map containing image data from the platform.
  ///
  /// Returns a [CameraImage] instance populated with the image data.
  factory CameraImage.fromJson(Map<dynamic, dynamic> json) {
    // Extract image dimensions.
    final int width = json['width'] as int;
    final int height = json['height'] as int;

    // Extract optional metadata.
    final int? timestampUs = json['monotonicTimestampUs'] as int?;
    final int? bufferAddress = json['nativeBufferAddress'] as int?;

    // Parse the image planes from the map.
    final List<dynamic> planesList = json['planes'] as List<dynamic>;
    final List<Plane> planes = planesList.map((dynamic p) {
      final Map<dynamic, dynamic> planeMap = p as Map<dynamic, dynamic>;
      return Plane(
        bytes: planeMap['bytes'] as Uint8List,
        bytesPerRow: planeMap['bytesPerRow'] as int,
        bytesPerPixel: planeMap['bytesPerPixel'] as int?,
        width: planeMap['width'] as int?,
        height: planeMap['height'] as int?,
      );
    }).toList();

    return CameraImage(
      width: width,
      height: height,
      format: const ImageFormat(ImageFormatGroup.bgra8888, raw: 0x20),
      planes: planes,
      monotonicTimestampUs: timestampUs,
      nativeBufferAddress: bufferAddress,
    );
  }
}
