// test/domain/entities/device_connection_test.dart

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  group('DeviceConnection', () {
    test('fromJson decodes connected event correctly', () {
      final json = {'deviceNode': '/dev/video0', 'action': 'add'};
      final connection = DeviceConnection.fromJson(json);

      expect(connection.deviceNode, '/dev/video0');
      expect(connection.state, DeviceConnectionState.connected);
    });

    test('fromJson decodes disconnected event correctly', () {
      final json = {'deviceNode': '/dev/video1', 'action': 'remove'};
      final connection = DeviceConnection.fromJson(json);

      expect(connection.deviceNode, '/dev/video1');
      expect(connection.state, DeviceConnectionState.disconnected);
    });

    test('toJson serializes connected state correctly', () {
      const connection = DeviceConnection(
        deviceNode: '/dev/video0',
        state: DeviceConnectionState.connected,
      );
      final json = connection.toJson();

      expect(json['deviceNode'], '/dev/video0');
      expect(json['action'], 'add');
    });

    test('toJson serializes disconnected state correctly', () {
      const connection = DeviceConnection(
        deviceNode: '/dev/video1',
        state: DeviceConnectionState.disconnected,
      );
      final json = connection.toJson();

      expect(json['deviceNode'], '/dev/video1');
      expect(json['action'], 'remove');
    });

    test('toString returns valid JSON string', () {
      const connection = DeviceConnection(
        deviceNode: '/dev/video0',
        state: DeviceConnectionState.connected,
      );
      final str = connection.toString();
      final decoded = jsonDecode(str);

      expect(decoded['deviceNode'], '/dev/video0');
      expect(decoded['action'], 'add');
    });

    test('equality checks are correct', () {
      const connection1 = DeviceConnection(
        deviceNode: '/dev/video0',
        state: DeviceConnectionState.connected,
      );
      const connection2 = DeviceConnection(
        deviceNode: '/dev/video0',
        state: DeviceConnectionState.connected,
      );
      const connection3 = DeviceConnection(
        deviceNode: '/dev/video0',
        state: DeviceConnectionState.disconnected,
      );

      expect(connection1, connection2);
      expect(connection1, isNot(connection3));
    });
  });
}
