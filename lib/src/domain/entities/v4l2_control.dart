// lib/src/domain/entities/v4l2_control.dart

import 'dart:convert';

/// Represents a V4L2 hardware control description on Linux.
///
/// This entity holds complete information about a single V4L2 control
/// available on a camera device. V4L2 controls are used to adjust various
/// hardware parameters of the camera sensor and image processing pipeline.
///
/// Common V4L2 controls include:
/// - Image quality: brightness, contrast, saturation, hue
/// - Exposure: exposure time, gain, aperture
/// - Focus: focus position, auto-focus enable
/// - White balance: red/blue balance, auto-white balance enable
/// - Color effects: color effects, rotation, flip
/// - Other: zoom, pan, tilt, scene mode, power line frequency
///
/// Each control has a defined value range, step size, and a default value.
/// Controls can be read-only (flags) or disabled depending on the device
/// state and capabilities.
///
/// See also: V4L2 specification at https://www.kernel.org/doc/html/latest/userspace-api/media/v4l/
class V4L2Control {
  /// V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
  ///
  /// This is the unique identifier for the control as defined in the
  /// Linux V4L2 headers (linux/videodev2.h).
  final int id;

  /// Human-readable name of the control.
  ///
  /// This string provides a descriptive name for the control (e.g.,
  /// "Brightness", "Contrast", "Exposure Time (Absolute)").
  final String name;

  /// Control type (V4L2_CTRL_TYPE_*).
  ///
  /// Specifies the data type of the control value:
  /// - V4L2_CTRL_TYPE_INTEGER: Integer value
  /// - V4L2_CTRL_TYPE_BOOLEAN: Boolean (0 or 1)
  /// - V4L2_CTRL_TYPE_MENU: Menu selection
  /// - V4L2_CTRL_TYPE_BUTTON: Button/action
  /// - V4L2_CTRL_TYPE_INTEGER64: 64-bit integer
  /// - V4L2_CTRL_TYPE_STRING: String value
  /// - V4L2_CTRL_TYPE_BITMASK: Bitmask value
  /// - V4L2_CTRL_TYPE_INTEGER_MENU: Integer menu selection
  final int type;

  /// Minimum valid value for the control.
  ///
  /// The lowest value that can be set for this control. For boolean
  /// controls, this is typically 0.
  final int minimum;

  /// Maximum valid value for the control.
  ///
  /// The highest value that can be set for this control. For boolean
  /// controls, this is typically 1.
  final int maximum;

  /// Step size between valid values.
  ///
  /// Valid values are: minimum + n * step, where n is a non-negative
  /// integer such that the result does not exceed maximum.
  final int step;

  /// Default value of the control.
  ///
  /// The factory default value for the control as defined by the
  /// device driver.
  final int defaultValue;

  /// Current value of the control.
  ///
  /// The current value read from the device. This may differ from
  /// the defaultValue if the user has modified it.
  final int currentValue;

  /// Control flags (V4L2_CTRL_FLAG_*).
  ///
  /// Flags that provide additional information about the control:
  /// - V4L2_CTRL_FLAG_DISABLED: Control is disabled/not available
  /// - V4L2_CTRL_FLAG_GRABBED: Control is grabbed by another driver
  /// - V4L2_CTRL_FLAG_READ_ONLY: Control is read-only
  /// - V4L2_CTRL_FLAG_UPDATE: Control causes updates on change
  /// - V4L2_CTRL_FLAG_INACTIVE: Control is inactive
  /// - V4L2_CTRL_FLAG_SLIDER: Control is a slider
  /// - V4L2_CTRL_FLAG_WRITE_ONLY: Control is write-only
  /// - V4L2_CTRL_FLAG_VOLATILE: Control value can change spontaneously
  /// - V4L2_CTRL_FLAG_HAS_PAYLOAD: Control has payload data
  /// - V4L2_CTRL_FLAG_EXECUTE_ON_WRITE: Control executes on write
  /// - V4L2_CTRL_FLAG_MODIFY_LAYOUT: Control modifies layout
  final int flags;

  /// Creates a [V4L2Control] instance.
  ///
  /// Parameters:
  /// - [id]: The V4L2 control identifier.
  /// - [name]: The human-readable control name.
  /// - [type]: The control type (V4L2_CTRL_TYPE_*).
  /// - [minimum]: The minimum valid value.
  /// - [maximum]: The maximum valid value.
  /// - [step]: The step size between valid values.
  /// - [defaultValue]: The default value of the control.
  /// - [currentValue]: The current value of the control.
  /// - [flags]: Control flags (V4L2_CTRL_FLAG_*).
  const V4L2Control({
    required this.id,
    required this.name,
    required this.type,
    required this.minimum,
    required this.maximum,
    required this.step,
    required this.defaultValue,
    required this.currentValue,
    required this.flags,
  });

  /// Creates a [V4L2Control] from a JSON map received from the platform.
  ///
  /// This factory constructor parses the raw V4L2 control data from the
  /// platform into a typed [V4L2Control] entity.
  ///
  /// Parameters:
  /// - [map]: The raw map containing V4L2 control data.
  ///
  /// Returns a [V4L2Control] instance populated with the control data.
  factory V4L2Control.fromJson(Map<dynamic, dynamic> map) {
    return V4L2Control(
      id: map['id'] as int,
      name: map['name'] as String,
      type: map['type'] as int,
      minimum: map['minimum'] as int,
      maximum: map['maximum'] as int,
      step: map['step'] as int,
      defaultValue: map['defaultValue'] as int,
      currentValue: map['currentValue'] as int,
      flags: map['flags'] as int,
    );
  }

  /// Converts this [V4L2Control] to a JSON map.
  ///
  /// Returns a map containing all V4L2 control data for platform
  /// communication or persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'minimum': minimum,
      'maximum': maximum,
      'step': step,
      'defaultValue': defaultValue,
      'currentValue': currentValue,
      'flags': flags,
    };
  }

  @override
  String toString() {
    return jsonEncode({
      'id': id,
      'name': name,
      'type': type,
      'minimum': minimum,
      'maximum': maximum,
      'step': step,
      'defaultValue': defaultValue,
      'currentValue': currentValue,
      'flags': flags,
    });
  }
}
