// lib/src/domain/entities/camera_description.dart

import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../value_objects/device_capability.dart';

/// A physical video capture device connected to the host system.
///
/// The [CameraDescription] encapsulates all hardware-level information about
/// a video capture device, including its system path, driver details, and
/// capability sets. This entity serves as the foundational description used
/// by the camera system to identify and configure capture sessions.
class CameraDescription extends Equatable {
  /// Zero-based index identifying the camera in the system's device list.
  ///
  /// This index is typically assigned by the operating system during device
  /// enumeration and may not be stable across system reboots or device
  /// reconnections.
  final int index;

  /// Absolute system file path representing the device node.
  ///
  /// On Linux systems, this follows the pattern `/dev/video[0-9]+`. This path
  /// is used by the underlying platform APIs to open and interact with the
  /// camera hardware.
  final String node;

  /// Human-readable name of the camera device.
  ///
  /// This name is typically provided by the device firmware or driver and may
  /// include model information (e.g., "Logitech Webcam C920").
  final String name;

  /// Name of the kernel driver module managing this camera device.
  ///
  /// Examples include "uvcvideo" for USB Video Class cameras or vendor-specific
  /// drivers for embedded camera modules.
  final String driver;

  /// Version string of the device driver.
  ///
  /// The format of this string is driver-specific and may follow semantic
  /// versioning or kernel-specific versioning schemes.
  final String driverVersion;

  /// Raw bitmask representing driver-level capabilities.
  ///
  /// This bitmask contains the unparsed capability flags as reported by the
  /// driver interface. Use [driverCapabilities] for the parsed set of
  /// [DeviceCapability] values.
  final int driverCapabilityBitmask;

  /// Parsed set of capabilities supported by the device driver.
  ///
  /// This set is derived from [driverCapabilityBitmask] and provides
  /// type-safe access to the driver's reported features. Each [DeviceCapability]
  /// corresponds to a specific hardware or software feature supported by the
  /// driver layer.
  final Set<DeviceCapability> driverCapabilities;

  /// Raw bitmask representing physical device-level capabilities.
  ///
  /// This bitmask contains the unparsed capability flags reported by the
  /// physical hardware. Use [deviceCapabilities] for the parsed set of
  /// [DeviceCapability] values.
  final int deviceCapabilityBitmask;

  /// Parsed set of capabilities supported by the physical camera hardware.
  ///
  /// This set is derived from [deviceCapabilityBitmask] and provides
  /// type-safe access to the hardware's actual feature set. Capabilities
  /// present here but not in [driverCapabilities] may indicate driver-level
  /// limitations or filtering.
  final Set<DeviceCapability> deviceCapabilities;

  /// System bus location information for the device.
  ///
  /// This string provides hardware identification details such as the USB bus
  /// and port address (e.g., "usb-0000:00:14.0-1.2"). This information is
  /// useful for distinguishing between multiple identical camera devices
  /// connected to the system.
  final String busInfo;

  /// Creates a [CameraDescription] instance.
  ///
  /// All parameters are required and should be obtained from the underlying
  /// platform's camera enumeration APIs. The [driverCapabilities] and
  /// [deviceCapabilities] sets should be parsed from their respective
  /// bitmask fields.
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

  @override
  bool get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'index': index,
      'node': node,
      'name': name,
      'driver': driver,
      'driverVersion': driverVersion,
      'driverCapabilityBitmask': driverCapabilityBitmask,
      'driverCapabilities': driverCapabilities.map((capability) => capability.toString()).toList(),
      'deviceCapabilityBitmask': deviceCapabilityBitmask,
      'deviceCapabilities': deviceCapabilities.map((capability) => capability.toString()).toList(),
      'busInfo': busInfo,
    });
  }

  @override
  List<Object?> get props => [
    index,
    node,
    name,
    driver,
    driverVersion,
    driverCapabilityBitmask,
    driverCapabilities.toList()..sort((a, b) => a.index.compareTo(b.index)),
    deviceCapabilityBitmask,
    deviceCapabilities.toList()..sort((a, b) => a.index.compareTo(b.index)),
    busInfo,
  ];
}
