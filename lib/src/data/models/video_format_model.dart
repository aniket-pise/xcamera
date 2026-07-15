// lib/src/data/models/video_format_model.dart

import '../../domain/value_objects/video_format.dart';

/// Data model representing a Video Format, extending the domain value object
/// with serialization capabilities.
///
/// The [VideoFormatModel] class provides JSON serialization and deserialization
/// functionality for [VideoFormat] objects, enabling seamless conversion
/// between the domain entity and the data structures used for platform
/// communication and persistence.
///
/// This model extends the immutable [VideoFormat] value object and adds
/// factory constructors and serialization methods for working with JSON data.
class VideoFormatModel extends VideoFormat {
  /// Creates a [VideoFormatModel] instance.
  ///
  /// All parameters are forwarded to the superclass constructor and are
  /// required for proper domain object instantiation.
  const VideoFormatModel({
    required super.pixelFormat,
    required super.pixelFormatName,
    required super.width,
    required super.height,
    required super.fps,
  });

  /// Decodes a Video Format configuration from a JSON map received from the
  /// platform.
  ///
  /// This factory constructor parses the raw JSON data returned by the
  /// platform's device enumeration APIs and constructs a complete
  /// [VideoFormatModel] instance.
  ///
  /// The [json] map must contain the following keys:
  /// - `pixelFormat`: The integer FourCC pixel format code.
  /// - `pixelFormatName`: The human-readable name of the format.
  /// - `width`: The integer width of the frame in pixels.
  /// - `height`: The integer height of the frame in pixels.
  /// - `fpsList`: A list of supported frame rates as numbers.
  ///
  /// Malformed or missing data will result in runtime exceptions.
  factory VideoFormatModel.fromJson(Map<String, dynamic> json) {
    return VideoFormatModel(
      pixelFormat: json['pixelFormat'] as int,
      pixelFormatName: json['pixelFormatName'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
      fps: List<num>.from(json['fps']).map((num fps) => fps.toDouble()).toList(),
    );
  }

  /// Encodes the model back into a JSON map.
  ///
  /// This method serializes the [VideoFormatModel] instance into a Map
  /// suitable for transmission to the platform layer or for persistence.
  ///
  /// The returned map contains the same keys as expected by [fromJson]:
  /// - `pixelFormat`: The integer FourCC pixel format code.
  /// - `pixelFormatName`: The human-readable name of the format.
  /// - `width`: The integer width of the frame in pixels.
  /// - `height`: The integer height of the frame in pixels.
  /// - `fps`: The list of supported frame rates.
  Map<String, dynamic> toJson() {
    return {
      'pixelFormat': pixelFormat,
      'pixelFormatName': pixelFormatName,
      'width': width,
      'height': height,
      'fps': fps,
    };
  }
}
