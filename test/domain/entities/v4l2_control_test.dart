// test/domain/entities/v4l2_control_test.dart

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  group('V4L2Control', () {
    test('fromJson decodes data correctly', () {
      final map = {
        'id': 9963776,
        'name': 'Brightness',
        'type': 1,
        'minimum': 0,
        'maximum': 255,
        'step': 1,
        'defaultValue': 128,
        'currentValue': 130,
        'flags': 0,
      };
      final control = V4L2Control.fromJson(map);

      expect(control.id, 9963776);
      expect(control.name, 'Brightness');
      expect(control.type, 1);
      expect(control.minimum, 0);
      expect(control.maximum, 255);
      expect(control.step, 1);
      expect(control.defaultValue, 128);
      expect(control.currentValue, 130);
      expect(control.flags, 0);
    });

    test('toJson serializes correctly', () {
      const control = V4L2Control(
        id: 9963776,
        name: 'Brightness',
        type: 1,
        minimum: 0,
        maximum: 255,
        step: 1,
        defaultValue: 128,
        currentValue: 130,
        flags: 0,
      );
      final json = control.toJson();

      expect(json['id'], 9963776);
      expect(json['name'], 'Brightness');
      expect(json['type'], 1);
      expect(json['minimum'], 0);
      expect(json['maximum'], 255);
      expect(json['step'], 1);
      expect(json['defaultValue'], 128);
      expect(json['currentValue'], 130);
      expect(json['flags'], 0);
    });

    test('toString returns valid JSON string', () {
      const control = V4L2Control(
        id: 9963776,
        name: 'Brightness',
        type: 1,
        minimum: 0,
        maximum: 255,
        step: 1,
        defaultValue: 128,
        currentValue: 130,
        flags: 0,
      );
      final str = control.toString();
      final decoded = jsonDecode(str);

      expect(decoded['id'], 9963776);
      expect(decoded['name'], 'Brightness');
      expect(decoded['type'], 1);
      expect(decoded['minimum'], 0);
      expect(decoded['maximum'], 255);
      expect(decoded['step'], 1);
      expect(decoded['defaultValue'], 128);
      expect(decoded['currentValue'], 130);
      expect(decoded['flags'], 0);
    });
  });
}
