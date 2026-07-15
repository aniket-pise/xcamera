// lib/src/domain/value_objects/frame_interval.dart

import 'dart:convert';
import 'dart:ui';

import 'package:equatable/equatable.dart';

/// Defines the type of frame interval specification supported by a video device.
///
/// Frame intervals can be specified in three different ways depending on the
/// device's capabilities and the granularity of timing control it exposes.
enum FrameIntervalType {
  /// A single discrete frame interval value.
  ///
  /// The device supports only one specific frame interval for the given
  /// resolution and pixel format combination.
  discrete,

  /// A continuous range of frame intervals.
  ///
  /// The device supports any frame interval between the minimum and maximum
  /// values, providing smooth timing adjustment capability.
  continuous,

  /// A stepwise range of frame intervals.
  ///
  /// The device supports frame intervals at discrete steps within a specified
  /// range, offering a compromise between flexibility and hardware constraints.
  stepwise,

  /// The frame interval type could not be determined.
  ///
  /// This value is used when the device driver does not report a valid
  /// interval type or when the type is not recognized.
  unknown,
}

/// Extension providing utility methods for [FrameIntervalType] enumeration.
///
/// This extension adds functionality to convert between the type-safe
/// [FrameIntervalType] enum and the raw integer values used by the
/// underlying platform APIs.
extension FrameIntervalTypeExtension on FrameIntervalType {
  /// Converts a raw integer value to its corresponding [FrameIntervalType].
  ///
  /// This method maps the integer values returned by the platform's video
  /// device APIs to the type-safe [FrameIntervalType] enum values.
  ///
  /// The mapping follows the V4L2 frame interval type constants:
  /// - `1` maps to [FrameIntervalType.discrete]
  /// - `2` maps to [FrameIntervalType.continuous]
  /// - `3` maps to [FrameIntervalType.stepwise]
  ///
  /// Any other value maps to [FrameIntervalType.unknown] to handle
  /// unrecognized or future type values.
  static FrameIntervalType fromValue(int value) {
    switch (value) {
      case 1:
        return FrameIntervalType.discrete;
      case 2:
        return FrameIntervalType.continuous;
      case 3:
        return FrameIntervalType.stepwise;
      default:
        return FrameIntervalType.unknown;
    }
  }
}

/// Represents a rational number as a numerator/denominator pair.
///
/// This class is used to represent frame intervals and frame rates in a
/// precise fractional format, avoiding floating-point precision issues.
class Fraction extends Equatable {
  /// The numerator of the fraction.
  final int numerator;

  /// The denominator of the fraction.
  final int denominator;

  /// Creates a [Fraction] instance with the specified numerator and denominator.
  ///
  /// Both values must be positive integers. The denominator must not be zero.
  const Fraction({
    required this.numerator,
    required this.denominator,
  });

  /// Computes the frames per second (FPS) value from the fraction.
  ///
  /// The FPS is calculated as denominator divided by numerator, which
  /// represents the frame duration in seconds.
  double get fps => denominator / numerator;

  /// Creates a [Fraction] instance from a JSON map.
  ///
  /// The [json] map must contain the keys 'numerator' and 'denominator'
  /// with integer values. The denominator must not be zero.
  factory Fraction.fromJson(Map<String, dynamic> json) {
    return Fraction(
      numerator: json['numerator'] as int,
      denominator: json['denominator'] as int,
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'numerator': numerator,
      'denominator': denominator,
      'fps': fps,
    });
  }

  @override
  List<Object> get props => [numerator, denominator];
}

/// Represents a continuous range of frame intervals.
///
/// This class defines a continuous interval between a minimum and maximum
/// frame interval, indicating that any value within this range is supported
/// by the device.
class ContinuousInterval extends Equatable {
  /// The minimum frame interval in the continuous range.
  final Fraction min;

  /// The maximum frame interval in the continuous range.
  final Fraction max;

  /// Creates a [ContinuousInterval] instance with the specified range bounds.
  ///
  /// The [min] value must be less than or equal to the [max] value.
  const ContinuousInterval({
    required this.min,
    required this.max,
  });

  /// Creates a [ContinuousInterval] instance from a JSON map.
  ///
  /// The [json] map must contain the keys 'min' and 'max', each containing
  /// a nested JSON map that can be decoded by [Fraction.fromJson].
  factory ContinuousInterval.fromJson(Map<String, dynamic> json) {
    return ContinuousInterval(
      min: Fraction.fromJson(Map<String, dynamic>.from(json['min'])),
      max: Fraction.fromJson(Map<String, dynamic>.from(json['max'])),
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'min': min.toString(),
      'max': max.toString(),
    });
  }

  @override
  List<Object> get props => [min, max];
}

/// Represents a stepwise range of frame intervals.
///
/// This class defines a range of frame intervals with discrete steps,
/// indicating that only specific interval values within the range are
/// supported by the device.
class StepwiseInterval extends Equatable {
  /// The minimum frame interval in the stepwise range.
  final Fraction min;

  /// The maximum frame interval in the stepwise range.
  final Fraction max;

  /// The step size between consecutive frame interval values.
  ///
  /// Valid frame intervals within the range are calculated as:
  /// `min + n * step` where `n` is a non-negative integer such that the
  /// result is less than or equal to [max].
  final Fraction step;

  /// Creates a [StepwiseInterval] instance with the specified range and step.
  ///
  /// The [min] value must be less than or equal to the [max] value, and
  /// the [step] must be a positive value.
  const StepwiseInterval({
    required this.min,
    required this.max,
    required this.step,
  });

  /// Creates a [StepwiseInterval] instance from a JSON map.
  ///
  /// The [json] map must contain the keys 'min', 'max', and 'step', each
  /// containing a nested JSON map that can be decoded by [Fraction.fromJson].
  factory StepwiseInterval.fromJson(Map<String, dynamic> json) {
    return StepwiseInterval(
      min: Fraction.fromJson(Map<String, dynamic>.from(json['min'])),
      max: Fraction.fromJson(Map<String, dynamic>.from(json['max'])),
      step: Fraction.fromJson(Map<String, dynamic>.from(json['step'])),
    );
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'min': min.toString(),
      'max': max.toString(),
      'step': step.toString(),
    });
  }

  @override
  List<Object> get props => [min, max, step];
}

/// A discriminated union of frame interval value types.
///
/// This class holds one of three possible frame interval specifications:
/// a discrete value, a continuous range, or a stepwise range. Exactly one
/// of the optional fields will be non-null based on the interval type.
class FrameIntervalValue extends Equatable {
  /// The discrete frame interval value.
  ///
  /// This field is non-null when the interval type is [FrameIntervalType.discrete].
  final Fraction? discrete;

  /// The continuous frame interval range.
  ///
  /// This field is non-null when the interval type is [FrameIntervalType.continuous].
  final ContinuousInterval? continuous;

  /// The stepwise frame interval range.
  ///
  /// This field is non-null when the interval type is [FrameIntervalType.stepwise].
  final StepwiseInterval? stepwise;

  /// Creates a [FrameIntervalValue] instance with one of the three interval types.
  ///
  /// Exactly one of [discrete], [continuous], or [stepwise] should be provided.
  const FrameIntervalValue({
    this.discrete,
    this.continuous,
    this.stepwise,
  });

  /// Creates a [FrameIntervalValue] instance from a JSON map.
  ///
  /// The [json] map may contain the keys 'discrete', 'continuous', or
  /// 'stepwise', depending on the interval type. Each key, if present,
  /// contains a nested JSON map that can be decoded by the appropriate
  /// [Fraction.fromJson], [ContinuousInterval.fromJson], or
  /// [StepwiseInterval.fromJson] method.
  ///
  /// Only one of the three fields should be non-null in the JSON data,
  /// matching the interval type that was originally serialized.
  factory FrameIntervalValue.fromJson(Map<String, dynamic> json) {
    return FrameIntervalValue(
      discrete: (() {
        if (json['discrete'] != null) {
          return Fraction.fromJson(Map<String, dynamic>.from(json['discrete']));
        } else {
          return null;
        }
      })(),
      continuous: (() {
        if (json['continuous'] != null) {
          return ContinuousInterval.fromJson(Map<String, dynamic>.from(json['continuous']));
        } else {
          return null;
        }
      })(),
      stepwise: (() {
        if (json['stepwise'] != null) {
          return StepwiseInterval.fromJson(Map<String, dynamic>.from(json['stepwise']));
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
      'discrete': discrete?.toString(),
      'continuous': continuous?.toString(),
      'stepwise': stepwise?.toString(),
    });
  }

  @override
  List<Object?> get props => [discrete, continuous, stepwise];
}

/// Represents the frame interval capabilities of a video device.
///
/// A [FrameInterval] describes the supported timing relationships between
/// consecutive frames for a specific resolution and pixel format combination.
/// The interval can be expressed as a discrete value, a continuous range,
/// or a stepwise range depending on the device's capabilities.
class FrameInterval extends Equatable {
  /// The index of the frame interval in the device's interval list.
  ///
  /// This index is used to identify the interval when enumerating the
  /// device's capabilities and may be used for internal reference.
  final int index;

  /// The resolution this interval applies to.
  ///
  /// Frame intervals are specific to a particular frame size, as different
  /// resolutions may have different timing constraints.
  final Size frameSize;

  /// The FourCC pixel format bitmask this interval applies to.
  ///
  /// This bitmask represents the pixel format in FourCC encoding, which
  /// is used to identify the format of the video data.
  final int pixelFormatBitmask;

  /// The type of frame interval specification.
  ///
  /// Determines whether the interval is discrete, continuous, or stepwise,
  /// and consequently which field of [value] is populated.
  final FrameIntervalType type;

  /// The interval data containing the actual timing specification.
  ///
  /// This field holds the appropriate interval value based on the [type].
  final FrameIntervalValue value;

  /// Creates a [FrameInterval] instance with the specified parameters.
  ///
  /// All parameters are required and should be obtained from the device's
  /// interval enumeration APIs.
  const FrameInterval({
    required this.index,
    required this.frameSize,
    required this.pixelFormatBitmask,
    required this.type,
    required this.value,
  });

  /// Returns the frames per second for discrete intervals.
  ///
  /// This getter is only valid when [type] is [FrameIntervalType.discrete].
  /// Returns `null` for continuous, stepwise, or unknown interval types.
  double? get fps => discrete?.fps;

  /// Returns the FourCC pixel format string.
  ///
  /// The FourCC code is a 4-character identifier that uniquely identifies
  /// the pixel format (e.g., "YUYV", "NV12", "MJPG").
  String get pixelFormat {
    return String.fromCharCodes([
      pixelFormatBitmask & 0xFF,
      (pixelFormatBitmask >> 8) & 0xFF,
      (pixelFormatBitmask >> 16) & 0xFF,
      (pixelFormatBitmask >> 24) & 0xFF,
    ]);
  }

  /// Returns the discrete frame interval value.
  ///
  /// This getter returns the discrete value when [type] is
  /// [FrameIntervalType.discrete]; otherwise returns `null`.
  Fraction? get discrete {
    if (type == FrameIntervalType.discrete) {
      return value.discrete;
    } else {
      return null;
    }
  }

  /// Returns the continuous frame interval range.
  ///
  /// This getter returns the continuous range when [type] is
  /// [FrameIntervalType.continuous]; otherwise returns `null`.
  ContinuousInterval? get continuous {
    if (type == FrameIntervalType.continuous) {
      return value.continuous;
    } else {
      return null;
    }
  }

  /// Returns the stepwise frame interval range.
  ///
  /// This getter returns the stepwise range when [type] is
  /// [FrameIntervalType.stepwise]; otherwise returns `null`.
  StepwiseInterval? get stepwise {
    if (type == FrameIntervalType.stepwise) {
      return value.stepwise;
    } else {
      return null;
    }
  }

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'index': index,
      'frameSize': {
        'width': frameSize.width,
        'height': frameSize.height,
      },
      'pixelFormatBitmask': pixelFormatBitmask,
      'pixelFormat': pixelFormat,
      'type': type.name,
      'value': value.toString(),
    });
  }

  @override
  List<Object> get props => [index, frameSize, pixelFormatBitmask, type, value];
}
