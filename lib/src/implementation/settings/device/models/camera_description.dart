// File Path: xcamera/lib/src/implementation/settings/device/models/camera_description.dart

import 'dart:convert';

import 'package:xcamera/src/ffi/enum/enum.dart';

/// Represents the technical description of a camera device and its capabilities.
///
/// This class contains essential metadata required to identify and select
/// camera devices, including information such as device paths, driver details,
/// and supported features.
///
/// It encapsulates the camera's configuration, making it easier to interact
/// with the camera system.
class CameraDescription {
  /// The system-assigned index (e.g., 0 for /dev/video0) used to uniquely identify the device.
  final int index;

  /// Filesystem path to the device node (e.g., /dev/video0), which can be used to interact with the camera.
  final String node;

  /// Human-readable name of the camera as provided by the hardware.
  final String name;

  /// The kernel driver module name associated with the camera device.
  final String driver;

  /// The version of the driver in major.minor.patch format (e.g., 4.19.0).
  final String driverVersion;

  /// Raw bitmask value representing the driver's declared capabilities.
  final int driverCapabilityBitmask;

  /// Parsed set of driver capabilities from the [driverCapabilityBitmask].
  final Set<DeviceCapability> driverCapabilities;

  /// Raw bitmask value representing the actual hardware-supported capabilities.
  final int deviceCapabilityBitmask;

  /// Parsed set of device capabilities from the [deviceCapabilityBitmask].
  final Set<DeviceCapability> deviceCapabilities;

  /// Physical connection information of the camera, typically a bus or device identifier.
  final String busInfo;

  /// Creates a new [CameraDescription] instance with detailed hardware metadata.
  ///
  /// Each parameter provides a specific piece of information about the camera’s
  /// identity, driver, and capabilities:
  ///
  /// - [index]: System-assigned numeric index identifying the device.
  /// - [node]: The absolute filesystem path to the camera device node.
  /// - [name]: Human-readable name of the camera as reported by the hardware.
  /// - [driver]: Kernel driver module name handling this camera device.
  /// - [driverVersion]: Version string of the active driver.
  /// - [driverCapabilityBitmask]: Raw bitmask describing declared driver-level capabilities.
  /// - [driverCapabilities]: A parsed set of [DeviceCapability] values derived from [driverCapabilityBitmask].
  /// - [deviceCapabilityBitmask]: Raw bitmask describing hardware-supported capabilities.
  /// - [deviceCapabilities]: A parsed set of [DeviceCapability] values derived from [deviceCapabilityBitmask].
  /// - [busInfo]: Connection or interface information.
  ///
  /// All parameters are required and together fully describe a single camera device
  /// available to the system.
  const CameraDescription({
    required this.index,
    required this.node,
    required this.name,
    required this.driver,
    required this.driverVersion,
    required this.driverCapabilityBitmask,
    required this.driverCapabilities,
    required this.deviceCapabilityBitmask,
    required this.deviceCapabilities,
    required this.busInfo,
  });

  /// Returns a human-readable, indented JSON string representation of the camera.
  /// Uses standard double quotes and 2-space indentation for readability.
  @override
  String toString() {
    return const JsonEncoder.withIndent('  ').convert({
      'index': index,
      'node': node,
      'name': name,
      'driver': driver,
      'driverVersion': driverVersion,
      'driverCapabilityBitmask': '0x${driverCapabilityBitmask.toRadixString(16).padLeft(8, '0')}',
      'driverCapabilities': driverCapabilities.map((driverCapability) => driverCapability.name).toList(),
      'deviceCapabilityBitmask': '0x${deviceCapabilityBitmask.toRadixString(16).padLeft(8, '0')}',
      'deviceCapabilities': deviceCapabilities.map((driverCapability) => driverCapability.name).toList(),
      'busInfo': busInfo,
    });
  }
}
