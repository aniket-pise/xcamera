// lib/src/domain/value_objects/video_format.dart

import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Value object representing a video format configuration supported by a camera.
///
/// A [VideoFormat] encapsulates all the parameters that define a specific
/// video capture configuration, including the pixel format, frame dimensions,
/// and supported frame rates. This immutable value object is used throughout
/// the camera system to describe and compare video format capabilities.
///
/// Video formats are typically enumerated from the camera device and represent
/// the combinations of resolution and pixel format that the hardware supports
/// at various frame rates.
class VideoFormat extends Equatable {
  /// The raw FourCC pixel format code.
  ///
  /// This integer value represents the FourCC (four-character code) identifier
  /// for the pixel format, such as 'YUYV', 'NV12', or 'MJPG'. The FourCC code
  /// is a 32-bit value where each byte represents a character in the format
  /// identifier.
  ///
  /// Use [pixelFormatName] for a human-readable representation of this value.
  final int pixelFormat;

  /// Human-readable name of the format (e.g., "YUYV 4:2:2", "Motion-JPEG").
  ///
  /// This string provides a user-friendly display name for the pixel format,
  /// suitable for presentation in user interfaces or logs. It typically
  /// includes the FourCC code and a descriptive name of the format.
  final String pixelFormatName;

  /// The width of the video frame in pixels.
  ///
  /// This value represents the horizontal resolution of the video capture.
  /// Common values include 640, 1280, 1920, and 3840 for standard
  /// resolutions like VGA, HD, Full HD, and 4K respectively.
  final int width;

  /// The height of the video frame in pixels.
  ///
  /// This value represents the vertical resolution of the video capture.
  /// Common values include 480, 720, 1080, and 2160 for standard
  /// resolutions like VGA, HD, Full HD, and 4K respectively.
  final int height;

  /// List of supported frame rates (frames per second) for this resolution.
  ///
  /// Each value in the list represents a frame rate that the camera device
  /// supports for the given pixel format and resolution combination.
  /// Frame rates are typically expressed as floating-point values (e.g.,
  /// 30.0, 60.0, 120.0) and may include fractional rates like 29.97.
  ///
  /// The list is sorted in ascending order and contains only the frame
  /// rates that are actually supported by the hardware for this format.
  final List<double> fps;

  /// Creates a [VideoFormat] instance with the specified configuration.
  ///
  /// All parameters are required and should be obtained from the device's
  /// format enumeration APIs. The [pixelFormat] should be a valid FourCC
  /// code, and [fps] should contain at least one supported frame rate.
  const VideoFormat({
    required this.pixelFormat,
    required this.pixelFormatName,
    required this.width,
    required this.height,
    required this.fps,
  });

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'pixelFormat': pixelFormat,
      'pixelFormatName': pixelFormatName,
      'width': width,
      'height': height,
      'fps': fps,
    });
  }

  @override
  List<Object?> get props => [
    pixelFormat,
    pixelFormatName,
    width,
    height,
    fps,
  ];
}
