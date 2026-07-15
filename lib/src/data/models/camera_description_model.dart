// lib/src/data/models/camera_description_model.dart

import '../../domain/entities/camera_description.dart';
import '../../domain/value_objects/device_capability.dart';

/// Data model representing a camera description, extending the domain entity
/// with serialization logic.
///
/// The [CameraDescriptionModel] class provides JSON serialization and
/// deserialization functionality for [CameraDescription] objects, enabling
/// seamless conversion between the domain entity and the data structures
/// used for platform communication.
///
/// This model extends the immutable [CameraDescription] entity and adds
/// factory constructors and serialization methods for working with JSON data.
class CameraDescriptionModel extends CameraDescription {
  /// Creates a [CameraDescriptionModel] instance.
  ///
  /// All parameters are forwarded to the superclass constructor and are
  /// required for proper domain entity instantiation.
  const CameraDescriptionModel({
    required super.index,
    required super.node,
    required super.name,
    required super.driver,
    required super.driverVersion,
    required super.driverCapabilityBitmask,
    required super.driverCapabilities,
    required super.deviceCapabilityBitmask,
    required super.deviceCapabilities,
    required super.busInfo,
  });

  /// Decodes a camera description from a JSON map received from the platform.
  ///
  /// This factory constructor parses the raw JSON data returned by the
  /// platform's device enumeration APIs and constructs a complete
  /// [CameraDescriptionModel] instance.
  ///
  /// The [json] map must contain the following keys:
  /// - `index`: The integer index of the camera.
  /// - `node`: The string system file path of the device node.
  /// - `name`: The string human-readable name of the camera.
  /// - `driver`: The string name of the device driver.
  /// - `driverVersion`: The string version of the device driver.
  /// - `driverCapabilityBitmask`: The integer driver capability bitmask.
  /// - `deviceCapabilityBitmask`: The integer device capability bitmask.
  /// - `busInfo`: The string system bus location information.
  ///
  /// The capability bitmasks are automatically parsed into their respective
  /// [DeviceCapability] sets using [DeviceCapabilityExtension.fromBitmask].
  ///
  /// Malformed or missing data will result in runtime exceptions.
  factory CameraDescriptionModel.fromJson(Map<String, dynamic> json) {
    final int driverCapabilityBitmask = json['driverCapabilityBitmask'] as int;
    final int deviceCapabilityBitmask = json['deviceCapabilityBitmask'] as int;

    return CameraDescriptionModel(
      index: json['index'] as int,
      node: json['node'] as String,
      name: json['name'] as String,
      driver: json['driver'] as String,
      driverVersion: json['driverVersion'] as String,
      driverCapabilityBitmask: driverCapabilityBitmask,
      driverCapabilities: DeviceCapabilityExtension.fromBitmask(driverCapabilityBitmask),
      deviceCapabilityBitmask: deviceCapabilityBitmask,
      deviceCapabilities: DeviceCapabilityExtension.fromBitmask(deviceCapabilityBitmask),
      busInfo: json['busInfo'] as String,
    );
  }

  /// Encodes the model back into a JSON map.
  ///
  /// This method serializes the [CameraDescriptionModel] instance into a Map
  /// suitable for transmission to the platform layer or for persistence.
  ///
  /// The returned map contains the following keys:
  /// - `index`: The integer index of the camera.
  /// - `node`: The string system file path of the device node.
  /// - `name`: The string human-readable name of the camera.
  /// - `driver`: The string name of the device driver.
  /// - `driverVersion`: The string version of the device driver.
  /// - `driverCapabilityBitmask`: The integer driver capability bitmask.
  /// - `deviceCapabilityBitmask`: The integer device capability bitmask.
  /// - `busInfo`: The string system bus location information.
  ///
  /// Note that the parsed capability sets ([driverCapabilities] and
  /// [deviceCapabilities]) are not included in the serialized output,
  /// as they can be reconstructed from their respective bitmasks.
  Map<String, dynamic> toJson() {
    return {
      'index': index,
      'node': node,
      'name': name,
      'driver': driver,
      'driverVersion': driverVersion,
      'driverCapabilityBitmask': driverCapabilityBitmask,
      'deviceCapabilityBitmask': deviceCapabilityBitmask,
      'busInfo': busInfo,
    };
  }
}
