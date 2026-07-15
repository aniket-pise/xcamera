// lib/src/data/models/frame_size_model.dart

import '../../domain/value_objects/frame_size.dart';

/// Serialization model extending [FrameSize] with V4L2 map decoding.
///
/// The [FrameSizeModel] class provides JSON serialization capabilities
/// for [FrameSize] objects, enabling seamless conversion between the
/// domain entity and the data structures received from platform-level
/// V4L2 device queries.
///
/// This model extends the immutable [FrameSize] value object and adds
/// a factory constructor for decoding raw platform data into a structured
/// domain object.
class FrameSizeModel extends FrameSize {
  /// Creates a [FrameSizeModel] instance.
  ///
  /// All parameters are forwarded to the superclass constructor and are
  /// required for proper domain object instantiation. The [frameIntervals]
  /// parameter is optional and may be populated after the frame size is
  /// created.
  const FrameSizeModel({
    required super.index,
    required super.pixelFormatBitmask,
    required super.type,
    required super.value,
    super.frameIntervals,
  });

  /// Decodes a frame size configuration from a JSON map received from the
  /// platform.
  ///
  /// This factory constructor parses the raw JSON data returned by the
  /// platform's V4L2 device enumeration APIs and constructs a complete
  /// [FrameSizeModel] instance.
  ///
  /// The [json] map must contain the following keys:
  /// - `index`: The integer index of the frame size.
  /// - `width`: The integer width of the frame size in pixels.
  /// - `height`: The integer height of the frame size in pixels.
  /// - `pixelFormat`: The integer FourCC pixel format code.
  /// - `type`: The integer frame size type value.
  /// - `value`: A nested JSON map containing the size data.
  ///
  /// The structure of the `value` map varies based on the size type:
  /// - For [FrameSizeType.discrete], it contains a JSON map with 'width'
  ///   and 'height' fields.
  /// - For [FrameSizeType.continuous], it contains 'min' and 'max' nested
  ///   JSON maps, each with 'width' and 'height' fields.
  /// - For [FrameSizeType.stepwise], it contains 'min', 'max', and 'step'
  ///   nested JSON maps, each with 'width' and 'height' fields.
  ///
  /// The [json] parameter must contain all required fields for the
  /// specified size type. Malformed or missing data will result in
  /// runtime exceptions.
  factory FrameSizeModel.fromJson(Map<String, dynamic> json) {
    return FrameSizeModel(
      index: json['index'] as int,
      pixelFormatBitmask: json['pixelFormat'] as int,
      type: FrameSizeTypeExtension.fromValue(json['type'] as int),
      value: FrameSizeValue.fromJson(Map<String, dynamic>.from(json['value'])),
    );
  }
}
