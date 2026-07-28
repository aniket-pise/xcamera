// test/domain/entities/motion_snapshot_test.dart

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  group('MotionSnapshot', () {
    test('fromJson decodes data correctly', () {
      final json = {
        'textureId': 42,
        'motionPercentage': 45.5,
        'isMotionDetected': true,
        'timestampUs': 12345678,
      };
      final snapshot = MotionSnapshot.fromJson(json);

      expect(snapshot.textureId, 42);
      expect(snapshot.motionPercentage, 45.5);
      expect(snapshot.isMotionDetected, true);
      expect(snapshot.timestampUs, 12345678);
    });

    test('toJson serializes correctly', () {
      const snapshot = MotionSnapshot(
        textureId: 42,
        motionPercentage: 45.5,
        isMotionDetected: true,
        timestampUs: 12345678,
      );
      final json = snapshot.toJson();

      expect(json['textureId'], 42);
      expect(json['motionPercentage'], 45.5);
      expect(json['isMotionDetected'], true);
      expect(json['timestampUs'], 12345678);
    });

    test('toString returns valid JSON string', () {
      const snapshot = MotionSnapshot(
        textureId: 42,
        motionPercentage: 45.5,
        isMotionDetected: true,
        timestampUs: 12345678,
      );
      final str = snapshot.toString();
      final decoded = jsonDecode(str);

      expect(decoded['textureId'], 42);
      expect(decoded['motionPercentage'], 45.5);
      expect(decoded['isMotionDetected'], true);
      expect(decoded['timestampUs'], 12345678);
    });

    test('equality checks are correct', () {
      const snapshot1 = MotionSnapshot(
        textureId: 42,
        motionPercentage: 45.5,
        isMotionDetected: true,
        timestampUs: 12345678,
      );
      const snapshot2 = MotionSnapshot(
        textureId: 42,
        motionPercentage: 45.5,
        isMotionDetected: true,
        timestampUs: 12345678,
      );
      const snapshot3 = MotionSnapshot(
        textureId: 42,
        motionPercentage: 10.0,
        isMotionDetected: false,
        timestampUs: 12345678,
      );

      expect(snapshot1, snapshot2);
      expect(snapshot1, isNot(snapshot3));
    });
  });
}
