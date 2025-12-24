// File Path: xcamera/lib/src/implementation/settings/format/enumerator/models/frame_size.dart

import 'dart:convert';
import 'dart:ui';

import 'package:xcamera/src/ffi/enum/enum.dart';

import 'frame_interval.dart';

/// Represents a continuous size range with minimum and maximum dimensions.
typedef ContinuousSize = ({Size min, Size max});

/// Represents a stepwise size range with minimum, maximum, and step dimensions.
typedef StepwiseSize = ({Size min, Size max, Size step});

/// Represents a discrete frame size supported by a camera device.
///
/// This class contains the dimensions (width and height) of a specific resolution
/// that the camera hardware is capable of producing. These values are typically
/// enumerated via the video driver and used to select appropriate stream resolutions.
///
/// It encapsulates the spatial resolution of video frames, aiding in format negotiation
/// and capability presentation.
class FrameSize {
  /// Index of this size entry in the device's supported size list.
  final int index;

  /// Pixel format code (fourcc) associated with this frame size.
  final int pixelFormatBitmask;

  /// Indicates whether the size is discrete, continuous, or a stepwise range.
  final FrameSizeType type;

  /// The actual frame size information.
  ///
  /// Contains either:
  /// - [discrete]: A fixed frame size (e.g., 1280×720) when [type] is [FrameSizeType.discrete]
  /// - [continuous]: A size range with min and max values when [type] is [FrameSizeType.continuous]
  /// - [stepwise]: A size range with min, max, and step values when [type] is [FrameSizeType.stepwise]
  final ({Size? discrete, ContinuousSize? continuous, StepwiseSize? stepwise}) size;

  /// Supported frame intervals for this size, if available.
  ///
  /// Each [FrameInterval] defines available frame rates for this resolution.
  /// This may be populated later after initial creation.
  final List<FrameInterval>? frameIntervals;

  /// Creates a new immutable [FrameSize] describing a camera resolution.
  ///
  /// This constructor defines the frame size, pixel format, type, and optional
  /// frame intervals for a specific camera stream configuration. It is used
  /// to represent discrete resolutions, continuous ranges, or stepwise ranges
  /// supported by the camera hardware.
  ///
  /// Parameters:
  /// - [index]: Position of this frame size in the camera's supported size list.
  /// - [pixelFormatBitmask]: Fourcc code indicating the pixel format for this size.
  /// - [type]: Type of frame size ([FrameSizeType.discrete], [FrameSizeType.continuous], or [FrameSizeType.stepwise]).
  /// - [size]: A record containing the actual frame dimensions:
  ///   - [discrete]: Fixed width and height when [type] is discrete.
  ///   - [continuous]: Minimum and maximum dimensions when [type] is continuous.
  ///   - [stepwise]: Minimum, maximum, and step dimensions when [type] is stepwise.
  /// - [frameIntervals]: Optional list of supported frame intervals ([FrameInterval]) for this size.
  const FrameSize({
    required this.index,
    required this.pixelFormatBitmask,
    required this.type,
    required this.size,
    this.frameIntervals,
  });

  /// Creates a copy of this [FrameSize] with updated frame intervals.
  ///
  /// Parameters:
  ///   - [intervals]: The new list of supported frame intervals to associate
  ///                  with this frame size. Pass `null` to clear existing intervals.
  ///
  /// Returns a new immutable [FrameSize] instance with all original values
  /// except the specified frame intervals.
  FrameSize copyWith({List<FrameInterval>? intervals}) {
    return FrameSize(
      index: index,
      pixelFormatBitmask: pixelFormatBitmask,
      type: type,
      size: size,
      frameIntervals: intervals ?? frameIntervals,
    );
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

  /// Gets the discrete size if this is a discrete frame size.
  ///
  /// Returns the fixed size when [type] is [FrameSizeType.discrete],
  /// or `null` for continuous and stepwise sizes.
  Size? get discrete => type == FrameSizeType.discrete ? size.discrete : null;

  /// Gets the continuous size range if this is a continuous frame size.
  ///
  /// Returns the size range when [type] is [FrameSizeType.continuous],
  /// or `null` for discrete and stepwise sizes.
  ContinuousSize? get continuous => type == FrameSizeType.continuous ? size.continuous : null;

  /// Gets the stepwise size range if this is a stepwise frame size.
  ///
  /// Returns the size range when [type] is [FrameSizeType.stepwise],
  /// or `null` for discrete and continuous sizes.
  StepwiseSize? get stepwise => type == FrameSizeType.stepwise ? size.stepwise : null;

  /// Returns a human-readable, indented JSON string representation of the frame size.
  ///
  /// This includes frame size type, pixel format, dimensions, and associated frame intervals
  /// (if available), each represented as a structured JSON object. The size data is adapted
  /// based on whether the type is discrete, continuous, or stepwise.
  ///
  /// Useful for logging, debugging, or UI inspection.
  @override
  String toString() {
    return const JsonEncoder.withIndent('  ').convert({
      'index': index,
      'pixelFormatBitmask': '0x${pixelFormatBitmask.toRadixString(16).padLeft(8, '0')}',
      'pixelFormat': pixelFormat,
      'type': type.name,
      'size': switch (type) {
        FrameSizeType.discrete => {
          'discrete': {
            'width': discrete?.width,
            'height': discrete?.height,
          },
        },
        FrameSizeType.continuous => {
          'continuous': {
            'min': {
              'width': continuous?.min.width,
              'height': continuous?.min.height,
            },
            'max': {
              'width': continuous?.max.width,
              'height': continuous?.max.height,
            },
          },
        },
        FrameSizeType.stepwise => {
          'stepwise': {
            'min': {
              'width': stepwise?.min.width,
              'height': stepwise?.min.height,
            },
            'max': {
              'width': stepwise?.max.width,
              'height': stepwise?.max.height,
            },
            'step': {
              'width': stepwise?.step.width,
              'height': stepwise?.step.height,
            },
          },
        },
        FrameSizeType.unknown => {'unknown': {}},
      },
      'frameIntervals': frameIntervals?.map((frameInterval) => jsonDecode(frameInterval.toString())).toList(),
    });
  }
}
