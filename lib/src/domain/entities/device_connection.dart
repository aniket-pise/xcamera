// lib/src/domain/entities/device_connection.dart

import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Represents the connection state of a camera device on Linux.
///
/// This enum tracks the current connection status of a video capture device
/// as reported by the udev subsystem. It is used to detect hotplug events
/// and manage device lifecycle.
///
/// The states correspond to:
/// - [connected]: The device is present and available for use.
/// - [disconnected]: The device has been removed or is no longer accessible.
///
/// Use this with [UdevListener] to receive real-time device connection
/// notifications.
enum DeviceConnectionState {
  /// The device is connected and available for camera operations.
  ///
  /// This state indicates that the device node exists and the device is
  /// ready to be opened and used for capture.
  connected,

  /// The device has been disconnected from the system.
  ///
  /// This state indicates that the device has been removed or is no longer
  /// accessible. The device node may no longer exist, and any open handles
  /// should be closed and resources released.
  disconnected,
}

/// Represents a camera hardware device connection event.
///
/// This entity encapsulates a device connection or disconnection event
/// received from the udev subsystem. It contains the device node path
/// and the new connection state.
///
/// Use this with [UdevListener] to receive real-time device connection
/// notifications and update the application's device list accordingly.
class DeviceConnection extends Equatable {
  /// The system file path to the camera device (e.g., "/dev/video0").
  final String deviceNode;

  /// The connection state of the device (connected or disconnected).
  final DeviceConnectionState state;

  /// Creates a [DeviceConnection] instance.
  ///
  /// Parameters:
  /// - [deviceNode]: The system path to the camera device.
  /// - [state]: The connection state of the device.
  const DeviceConnection({
    required this.deviceNode,
    required this.state,
  });

  /// Creates a [DeviceConnection] from a JSON map received from the platform.
  ///
  /// This factory constructor parses the raw udev event data and converts
  /// it into a typed [DeviceConnection] entity.
  ///
  /// Parameters:
  /// - [json]: The raw map containing device connection data.
  ///
  /// Returns a [DeviceConnection] instance populated with the connection data.
  factory DeviceConnection.fromJson(Map<String, dynamic> json) {
    final action = json['action'] as String? ?? 'add';
    return DeviceConnection(
      deviceNode: json['deviceNode'] as String? ?? '',
      state: (action == 'add' || action == 'connected') ? DeviceConnectionState.connected : DeviceConnectionState.disconnected,
    );
  }

  /// Converts this [DeviceConnection] to a JSON map.
  ///
  /// Returns a map containing the device node and the corresponding
  /// udev action ("add" for connected, "remove" for disconnected).
  Map<String, dynamic> toJson() {
    return {
      'deviceNode': deviceNode,
      'action': state == DeviceConnectionState.connected ? 'add' : 'remove',
    };
  }

  @override
  bool? get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'deviceNode': deviceNode,
      'action': state == DeviceConnectionState.connected ? 'add' : 'remove',
    });
  }

  @override
  List<Object?> get props => [deviceNode, state];
}
