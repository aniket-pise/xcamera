// lib/src/domain/value_objects/frame_size.dart

import 'dart:convert';
import 'dart:ui';

import 'package:equatable/equatable.dart';

import 'frame_interval.dart';

/// Enumeration of frame resolution modes under V4L2.
///
/// These values correspond to the different ways a video device can report
/// its supported frame sizes. The mode determines how the size information
/// is structured and how valid resolutions can be derived from the device's
/// capabilities.
enum FrameSizeType {
  /// A single discrete resolution (e.g., 640x480).
  ///
  /// The device supports exactly one specific resolution for the given
  /// pixel format and configuration.
  discrete,

  /// Continuous range of sizes from minimum to maximum.
  ///
  /// The device supports any resolution between the minimum and maximum
  /// dimensions, allowing arbitrary width and height combinations within
  /// the specified range.
  continuous,

  /// Stepwise range of sizes containing increment steps.
  ///
  /// The device supports resolutions at discrete steps within a specified
  /// range, where both width and height increment by fixed step values.
  stepwise,

  /// Unknown size configuration type.
  ///
  /// This value is used when the device driver does not report a valid
  /// size configuration type or when the type is not recognized.
  unknown,
}

/// Extension providing utility methods for [FrameSizeType] enumeration.
///
/// This extension adds functionality to convert between the type-safe
/// [FrameSizeType] enum and the raw integer values used by the
/// underlying platform APIs.
extension FrameSizeTypeExtension on FrameSizeType {
  /// Converts a raw integer value to its corresponding [FrameSizeType].
  ///
  /// This method maps the integer values returned by the platform's video
  /// device APIs to the type-safe [FrameSizeType] enum values.
  ///
  /// The mapping follows the V4L2 frame size type constants:
  /// - `1` maps to [FrameSizeType.discrete]
  /// - `2` maps to [FrameSizeType.continuous]
  /// - `3` maps to [FrameSizeType.stepwise]
  ///
  /// Any other value maps to [FrameSizeType.unknown] to handle
  /// unrecognized or future type values.
  static FrameSizeType fromValue(int value) {
    switch (value) {
      case 1:
        return FrameSizeType.discrete;
      case 2:
        return FrameSizeType.continuous;
      case 3:
        return FrameSizeType.stepwise;
      default:
        return FrameSizeType.unknown;
    }
  }
}

/// Represents a continuous range of frame sizes.
///
/// This class defines a rectangular range of supported resolutions between
/// a minimum and maximum size, indicating that any resolution within this
/// range is supported by the device.
class ContinuousSize extends Equatable {
  /// The minimum supported frame size (width and height).
  ///
  /// This represents the lower bound of the continuous size range.
  final Size min;

  /// The maximum supported frame size (width and height).
  ///
  /// This represents the upper bound of the continuous size range.
  final Size max;

  /// Creates a [ContinuousSize] instance with the specified range bounds.
  ///
  /// The [min] size must be less than or equal to the [max] size in both
  /// dimensions.
  const ContinuousSize({
    required this.min,
    required this.max,
  });

  /// Creates a [ContinuousSize] instance from a JSON map.
  ///
  /// The [json] map must contain the keys 'min' and 'max', each containing
  /// a nested JSON map with 'width' and 'height' fields as double values.
  factory ContinuousSize.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> min = Map<String, dynamic>.from(json['min']);
    final Map<String, dynamic> max = Map<String, dynamic>.from(json['max']);

    return ContinuousSize(
      min: Size(min['width'] as double, min['height'] as double),
      max: Size(max['width'] as double, max['height'] as double),
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'min': min,
      'max': max,
    });
  }

  @override
  List<Object?> get props => [min, max];
}

/// Represents a stepwise range of frame sizes.
///
/// This class defines a range of supported resolutions with discrete steps,
/// indicating that only specific size values within the range are supported
/// by the device. Valid resolutions can be calculated by adding multiples of
/// the step size to the minimum values.
class StepwiseSize extends Equatable {
  /// The minimum supported frame size (width and height).
  ///
  /// This represents the lower bound of the stepwise size range.
  final Size min;

  /// The maximum supported frame size (width and height).
  ///
  /// This represents the upper bound of the stepwise size range.
  final Size max;

  /// The step size for width and height increments.
  ///
  /// Valid resolutions within the range are calculated as:
  /// `width = min.width + n * step.width` and
  /// `height = min.height + n * step.height`
  /// where `n` is a non-negative integer such that the result does not
  /// exceed the [max] dimensions.
  final Size step;

  /// Creates a [StepwiseSize] instance with the specified range and step.
  ///
  /// The [min] size must be less than or equal to the [max] size in both
  /// dimensions, and the [step] must be positive in both dimensions.
  const StepwiseSize({
    required this.min,
    required this.max,
    required this.step,
  });

  /// Creates a [StepwiseSize] instance from a JSON map.
  ///
  /// The [json] map must contain the keys 'min', 'max', and 'step', each
  /// containing a nested JSON map with 'width' and 'height' fields as
  /// double values.
  factory StepwiseSize.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> min = Map<String, dynamic>.from(json['min']);
    final Map<String, dynamic> max = Map<String, dynamic>.from(json['max']);
    final Map<String, dynamic> step = Map<String, dynamic>.from(json['step']);

    return StepwiseSize(
      min: Size(min['width'] as double, min['height'] as double),
      max: Size(max['width'] as double, max['height'] as double),
      step: Size(step['width'] as double, step['height'] as double),
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'min': min,
      'max': max,
      'step': step,
    });
  }

  @override
  List<Object?> get props => [min, max, step];
}

/// A discriminated union of frame size value types.
///
/// This class holds one of three possible frame size specifications:
/// a discrete size, a continuous range, or a stepwise range. Exactly one
/// of the optional fields will be non-null based on the frame size type.
class FrameSizeValue extends Equatable {
  /// The discrete frame size value.
  ///
  /// This field is non-null when the size type is [FrameSizeType.discrete].
  final Size? discrete;

  /// The continuous frame size range.
  ///
  /// This field is non-null when the size type is [FrameSizeType.continuous].
  final ContinuousSize? continuous;

  /// The stepwise frame size range.
  ///
  /// This field is non-null when the size type is [FrameSizeType.stepwise].
  final StepwiseSize? stepwise;

  /// Creates a [FrameSizeValue] instance with one of the three size types.
  ///
  /// Exactly one of [discrete], [continuous], or [stepwise] should be provided.
  const FrameSizeValue({
    this.discrete,
    this.continuous,
    this.stepwise,
  });

  /// Creates a [FrameSizeValue] instance from a JSON map.
  ///
  /// The [json] map may contain the keys 'discrete', 'continuous', or
  /// 'stepwise', depending on the size type. Each key, if present,
  /// contains a nested JSON map that can be decoded by the appropriate
  /// method or constructor.
  ///
  /// - For 'discrete': The value is a JSON map with 'width' and 'height'
  ///   fields that are used to create a [Size] object directly.
  /// - For 'continuous': The value is a nested JSON map decoded by
  ///   [ContinuousSize.fromJson].
  /// - For 'stepwise': The value is a nested JSON map decoded by
  ///   [StepwiseSize.fromJson].
  ///
  /// Only one of the three keys should be non-null in the JSON data,
  /// matching the size type that was originally serialized.
  factory FrameSizeValue.fromJson(Map<String, dynamic> json) {
    return FrameSizeValue(
      discrete: (() {
        if (json['discrete'] != null) {
          final Map<String, dynamic> size = Map<String, dynamic>.from(json['discrete']);
          return Size(size['width'] as double, size['height'] as double);
        } else {
          return null;
        }
      })(),
      continuous: (() {
        if (json['continuous'] != null) {
          return ContinuousSize.fromJson(Map<String, dynamic>.from(json['continuous']));
        } else {
          return null;
        }
      })(),
      stepwise: (() {
        if (json['stepwise'] != null) {
          return StepwiseSize.fromJson(Map<String, dynamic>.from(json['stepwise']));
        } else {
          return null;
        }
      })(),
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'discrete': discrete,
      'continuous': continuous,
      'stepwise': stepwise,
    });
  }

  @override
  List<Object?> get props => [discrete, continuous, stepwise];
}

/// Value object representing supported frame sizes/resolutions for a camera format.
///
/// A [FrameSize] describes the resolution capabilities of a video device for
/// a specific pixel format. The size can be expressed as a discrete value,
/// a continuous range, or a stepwise range depending on the device's
/// capabilities. Optionally, it includes the supported frame intervals
/// for the given resolution.
class FrameSize extends Equatable {
  /// The index of the frame size option in the device's size list.
  ///
  /// This index is used to identify the size when enumerating the device's
  /// capabilities and may be used for internal reference.
  final int index;

  /// The bitmask representing the pixel format code.
  ///
  /// This integer value represents the FourCC code of the pixel format
  /// for which this size configuration applies. Use [pixelFormat] to get
  /// the human-readable FourCC string.
  final int pixelFormatBitmask;

  /// The format mode of this size option.
  ///
  /// Determines whether the size is discrete, continuous, or stepwise,
  /// and consequently which field of [value] is populated.
  final FrameSizeType type;

  /// The size values structured according to the calculation [type].
  ///
  /// This field holds the appropriate size specification based on the [type].
  final FrameSizeValue value;

  /// List of supported frame rate intervals for this size, if resolved.
  ///
  /// This optional list contains the [FrameInterval] objects that describe
  /// the timing capabilities for the specific resolution and pixel format
  /// combination. It may be `null` if intervals have not been resolved yet.
  final List<FrameInterval>? frameIntervals;

  /// Creates a [FrameSize] instance with the specified parameters.
  ///
  /// All parameters except [frameIntervals] are required and should be
  /// obtained from the device's size enumeration APIs.
  const FrameSize({
    required this.index,
    required this.pixelFormatBitmask,
    required this.type,
    required this.value,
    this.frameIntervals,
  });

  /// Parses the FourCC integer bitmask and returns its human-readable string code.
  ///
  /// The FourCC code is a 4-character identifier that uniquely identifies
  /// the pixel format (e.g., "YUYV", "NV12", "MJPG").
  String get pixelFormat {
    return String.fromCharCodes([
      (pixelFormatBitmask & 0xFF),
      (pixelFormatBitmask >> 8) & 0xFF,
      (pixelFormatBitmask >> 16) & 0xFF,
      (pixelFormatBitmask >> 24) & 0xFF,
    ]);
  }

  /// Returns the discrete size value.
  ///
  /// This getter returns the discrete size when [type] is
  /// [FrameSizeType.discrete]; otherwise returns `null`.
  Size? get discrete {
    if (type == FrameSizeType.discrete) {
      return value.discrete;
    } else {
      return null;
    }
  }

  /// Returns the continuous size boundaries.
  ///
  /// This getter returns the continuous range when [type] is
  /// [FrameSizeType.continuous]; otherwise returns `null`.
  ContinuousSize? get continuous {
    if (type == FrameSizeType.continuous) {
      return value.continuous;
    } else {
      return null;
    }
  }

  /// Returns the stepwise size increment steps.
  ///
  /// This getter returns the stepwise range when [type] is
  /// [FrameSizeType.stepwise]; otherwise returns `null`.
  StepwiseSize? get stepwise {
    if (type == FrameSizeType.stepwise) {
      return value.stepwise;
    } else {
      return null;
    }
  }

  /// Returns a copy of the [FrameSize] with the given parameters overridden.
  ///
  /// This method is primarily used to update the [frameIntervals] field
  /// after frame intervals have been resolved for this size.
  FrameSize copyWith({List<FrameInterval>? intervals}) {
    return FrameSize(
      index: index,
      pixelFormatBitmask: pixelFormatBitmask,
      type: type,
      value: value,
      frameIntervals: intervals ?? frameIntervals,
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'index': index,
      'pixelFormatBitmask': pixelFormatBitmask,
      'pixelFormat': pixelFormat,
      'type': type.name,
      'value': value.toString(),
      'frameIntervals': frameIntervals?.toString(),
    });
  }

  @override
  List<Object?> get props => [index, pixelFormatBitmask, type, value, frameIntervals];
}
