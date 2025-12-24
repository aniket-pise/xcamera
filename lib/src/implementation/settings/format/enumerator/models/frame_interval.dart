// File Path: xcamera/lib/src/implementation/settings/format/enumerator/models/frame_interval.dart

import 'dart:convert';
import 'dart:ui';

import 'package:xcamera/src/ffi/enum/enum.dart';

/// Represents a ratio, typically used for frame intervals (e.g., 1/30 for 30 FPS).
typedef Fraction = ({int numerator, int denominator});

/// Represents a range of fractions with defined minimum and maximum values for continuous intervals.
typedef ContinuousInterval = ({Fraction min, Fraction max});

/// Represents a range of fractions with defined minimum, maximum, and step values.
typedef StepwiseInterval = ({Fraction min, Fraction max, Fraction step});

/// Represents the time interval between consecutive frames at a given resolution.
///
/// This class describes the frame rate in terms of a fraction (numerator/denominator),
/// which corresponds to how often frames are delivered by the camera at a specific size.
///
/// It encapsulates the timing characteristics of the video stream, enabling precise
/// control over performance and synchronization requirements.
class FrameInterval {
  /// Position of this interval in the device's supported list.
  final int index;

  /// Dimensions of the video frame this interval applies to.
  final Size frameSize;

  /// Pixel format represented as a fourcc bitmask.
  final int pixelFormatBitmask;

  /// Indicates how the interval is defined: discrete, continuous, or stepwise.
  final FrameIntervalType type;

  /// The frame interval values.
  ///
  /// Contains either:
  /// - [discrete]: A fixed frame interval (e.g., 1/30 for 30 FPS) when [type] is [FrameIntervalType.discrete]
  /// - [continuous]: A continuous range with min and max values when [type] is [FrameIntervalType.continuous]
  /// - [stepwise]: A range with min, max, and step values when [type] is [FrameIntervalType.stepwise]
  final ({Fraction? discrete, ContinuousInterval? continuous, StepwiseInterval? stepwise}) interval;

  /// Creates a new immutable [FrameInterval] describing the time interval between frames.
  ///
  /// This constructor defines how frequently frames are delivered by the camera
  /// for a specific resolution and pixel format. The interval can be discrete,
  /// continuous, or stepwise, enabling precise control over frame rate and
  /// synchronization for video streaming or capture.
  ///
  /// Parameters:
  /// - [index]: Position of this interval in the device's supported interval list.
  /// - [frameSize]: The [Size] of the video frames this interval applies to.
  /// - [pixelFormatBitmask]: Fourcc code representing the pixel format for these frames.
  /// - [type]: The type of frame interval ([FrameIntervalType.discrete], [FrameIntervalType.continuous], or [FrameIntervalType.stepwise]).
  /// - [interval]: The actual interval values:
  ///   - [discrete]: Fixed interval (e.g., 1/30 for 30 FPS) when [type] is discrete.
  ///   - [continuous]: Minimum and maximum interval range when [type] is continuous.
  ///   - [stepwise]: Minimum, maximum, and step interval range when [type] is stepwise.
  const FrameInterval({
    required this.index,
    required this.frameSize,
    required this.pixelFormatBitmask,
    required this.type,
    required this.interval,
  });

  /// Calculates the frames per second (FPS) for discrete intervals.
  ///
  /// Returns the FPS value for discrete intervals, or `null` for non-discrete.
  /// For a discrete interval of 1/30, returns 30.0.
  double? get fps {
    if (discrete != null) {
      return discrete!.denominator / discrete!.numerator;
    }
    return null;
  }

  /// Converts the fourcc pixel format code to its string representation.
  ///
  /// Returns a 4-character string representing the pixel format.
  /// Example: 0x47504A4D → "MJPG"
  String get pixelFormat {
    return String.fromCharCodes([
      (pixelFormatBitmask & 0xFF),
      (pixelFormatBitmask >> 8) & 0xFF,
      (pixelFormatBitmask >> 16) & 0xFF,
      (pixelFormatBitmask >> 24) & 0xFF,
    ]);
  }

  /// Gets the discrete interval if this is a discrete frame interval.
  ///
  /// Returns the fixed interval when [type] is [FrameIntervalType.discrete],
  /// or `null` for other interval types.
  Fraction? get discrete => type == FrameIntervalType.discrete ? interval.discrete : null;

  /// Gets the continuous interval range if this is a continuous frame interval.
  ///
  /// Returns the interval range when [type] is [FrameIntervalType.continuous],
  /// or `null` for other interval types.
  ContinuousInterval? get continuous => type == FrameIntervalType.continuous ? interval.continuous : null;

  /// Gets the stepwise interval range if this is a stepwise frame interval.
  ///
  /// Returns the interval range when [type] is [FrameIntervalType.stepwise],
  /// or `null` for other interval types.
  StepwiseInterval? get stepwise => type == FrameIntervalType.stepwise ? interval.stepwise : null;

  /// Returns a human-readable, indented JSON string representation of the frame interval.
  ///
  /// This includes frame size, pixel format, interval type, and the actual interval values
  /// (discrete, continuous, or stepwise) depending on how the interval is defined.
  ///
  /// Useful for logging, debugging, or UI inspection.
  @override
  String toString() {
    return const JsonEncoder.withIndent('  ').convert({
      'index': index,
      'frameSize': {'width': frameSize.width, 'height': frameSize.height},
      'pixelFormatBitmask': '0x${pixelFormatBitmask.toRadixString(16).padLeft(8, '0')}',
      'pixelFormat': pixelFormat,
      'type': type.name,
      'interval': switch (type) {
        FrameIntervalType.discrete => {
          'discrete': {
            'numerator': discrete?.numerator,
            'denominator': discrete?.denominator,
            'fps': fps?.toStringAsFixed(2),
          },
        },
        FrameIntervalType.continuous => {
          'continuous': {
            'min': {
              'numerator': continuous?.min.numerator,
              'denominator': continuous?.min.denominator,
            },
            'max': {
              'numerator': continuous?.max.numerator,
              'denominator': continuous?.max.denominator,
            },
          },
        },
        FrameIntervalType.stepwise => {
          'stepwise': {
            'min': {
              'numerator': stepwise?.min.numerator,
              'denominator': stepwise?.min.denominator,
            },
            'max': {
              'numerator': stepwise?.max.numerator,
              'denominator': stepwise?.max.denominator,
            },
            'step': {
              'numerator': stepwise?.step.numerator,
              'denominator': stepwise?.step.denominator,
            },
          },
        },
        FrameIntervalType.unknown => {'unknown': {}},
      },
    });
  }
}
