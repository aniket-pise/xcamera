// lib/src/data/models/frame_interval_model.dart

import 'dart:ui';

import '../../domain/value_objects/frame_interval.dart';

/// Serialization model extending [FrameInterval] with V4L2 map decoding.
///
/// The [FrameIntervalModel] class provides JSON serialization capabilities
/// for [FrameInterval] objects, enabling seamless conversion between the
/// domain entity and the data structures received from platform-level
/// V4L2 device queries.
///
/// This model extends the immutable [FrameInterval] value object and adds
/// a factory constructor for decoding raw platform data into a structured
/// domain object.
class FrameIntervalModel extends FrameInterval {
  /// Creates a [FrameIntervalModel] instance.
  ///
  /// All parameters are forwarded to the superclass constructor and are
  /// required for proper domain object instantiation.
  const FrameIntervalModel({
    required super.index,
    required super.frameSize,
    required super.pixelFormatBitmask,
    required super.type,
    required super.value,
  });

  /// Decodes a frame interval from a JSON map received from the platform.
  ///
  /// This factory constructor parses the raw JSON data returned by the
  /// platform's V4L2 device enumeration APIs and constructs a complete
  /// [FrameIntervalModel] instance.
  ///
  /// The [json] map must contain the following keys:
  /// - `index`: The integer index of the frame interval.
  /// - `width`: The integer width of the frame size in pixels.
  /// - `height`: The integer height of the frame size in pixels.
  /// - `pixelFormat`: The integer FourCC pixel format code.
  /// - `type`: The integer frame interval type value.
  /// - `value`: A nested JSON map containing the interval data.
  ///
  /// The structure of the `value` map varies based on the interval type:
  /// - For [FrameIntervalType.discrete], it contains a single fraction with
  ///   'numerator' and 'denominator' fields.
  /// - For [FrameIntervalType.continuous], it contains 'min' and 'max'
  ///   objects, each with 'numerator' and 'denominator' fields.
  /// - For [FrameIntervalType.stepwise], it contains 'min', 'max', and 'step'
  ///   objects, each with 'numerator' and 'denominator' fields.
  ///
  /// The [json] parameter must contain all required fields for the
  /// specified interval type. Malformed or missing data will result in
  /// runtime exceptions.
  factory FrameIntervalModel.fromJson(Map<String, dynamic> json) {
    return FrameIntervalModel(
      index: json['index'] as int,
      frameSize: Size((json['width'] as int).toDouble(), (json['height'] as int).toDouble()),
      pixelFormatBitmask: json['pixelFormat'] as int,
      type: FrameIntervalTypeExtension.fromValue(json['type'] as int),
      value: FrameIntervalValue.fromJson(Map<String, dynamic>.from(json['value'])),
    );
  }
}
