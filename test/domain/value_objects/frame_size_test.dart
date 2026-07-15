// test/domain/value_objects/frame_size_test.dart

import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/domain/value_objects/frame_size.dart';

void main() {
  group('FrameSizeTypeExtension', () {
    test('fromValue maps correct integers to enum values', () {
      expect(FrameSizeTypeExtension.fromValue(1), FrameSizeType.discrete);
      expect(FrameSizeTypeExtension.fromValue(2), FrameSizeType.continuous);
      expect(FrameSizeTypeExtension.fromValue(3), FrameSizeType.stepwise);
      expect(FrameSizeTypeExtension.fromValue(0), FrameSizeType.unknown);
      expect(FrameSizeTypeExtension.fromValue(99), FrameSizeType.unknown);
    });
  });

  group('FrameSizeValue', () {
    test('fromJson decodes discrete type correctly', () {
      final json = {
        'discrete': {'width': 640.0, 'height': 480.0},
      };
      final value = FrameSizeValue.fromJson(json);
      expect(value.discrete, const Size(640, 480));
      expect(value.continuous, null);
      expect(value.stepwise, null);
    });

    test('fromJson decodes continuous type correctly', () {
      final json = {
        'continuous': {
          'min': {'width': 320.0, 'height': 240.0},
          'max': {'width': 1920.0, 'height': 1080.0},
        },
      };
      final value = FrameSizeValue.fromJson(json);
      expect(value.continuous?.min, const Size(320, 240));
      expect(value.continuous?.max, const Size(1920, 1080));
      expect(value.discrete, null);
    });

    test('fromJson decodes stepwise type correctly', () {
      final json = {
        'stepwise': {
          'min': {'width': 320.0, 'height': 240.0},
          'max': {'width': 1920.0, 'height': 1080.0},
          'step': {'width': 8.0, 'height': 8.0},
        },
      };
      final value = FrameSizeValue.fromJson(json);
      expect(value.stepwise?.min, const Size(320, 240));
      expect(value.stepwise?.max, const Size(1920, 1080));
      expect(value.stepwise?.step, const Size(8, 8));
      expect(value.discrete, null);
    });
  });
}
