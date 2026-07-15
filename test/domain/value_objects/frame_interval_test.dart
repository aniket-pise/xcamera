// test/domain/value_objects/frame_interval_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/domain/value_objects/frame_interval.dart';

void main() {
  group('FrameIntervalTypeExtension', () {
    test('fromValue maps correct integers to enum values', () {
      expect(FrameIntervalTypeExtension.fromValue(1), FrameIntervalType.discrete);
      expect(FrameIntervalTypeExtension.fromValue(2), FrameIntervalType.continuous);
      expect(FrameIntervalTypeExtension.fromValue(3), FrameIntervalType.stepwise);
      expect(FrameIntervalTypeExtension.fromValue(0), FrameIntervalType.unknown);
      expect(FrameIntervalTypeExtension.fromValue(99), FrameIntervalType.unknown);
    });
  });

  group('Fraction', () {
    test('fps calculates correct value', () {
      const frac = Fraction(numerator: 1, denominator: 30);
      expect(frac.fps, 30.0);

      const frac2 = Fraction(numerator: 1001, denominator: 30000);
      expect(frac2.fps, closeTo(29.97, 0.01));
    });

    test('equality checks numerator and denominator', () {
      expect(
        const Fraction(numerator: 1, denominator: 30),
        const Fraction(numerator: 1, denominator: 30),
      );
      expect(
        const Fraction(numerator: 1, denominator: 30),
        isNot(const Fraction(numerator: 1, denominator: 60)),
      );
    });

    test('fromJson decodes correctly', () {
      final json = {'numerator': 1, 'denominator': 60};
      final frac = Fraction.fromJson(json);
      expect(frac.numerator, 1);
      expect(frac.denominator, 60);
    });
  });

  group('FrameIntervalValue', () {
    test('fromJson decodes discrete type correctly', () {
      final json = {
        'discrete': {'numerator': 1, 'denominator': 30},
      };
      final value = FrameIntervalValue.fromJson(json);
      expect(value.discrete?.denominator, 30);
      expect(value.continuous, null);
      expect(value.stepwise, null);
    });

    test('fromJson decodes continuous type correctly', () {
      final json = {
        'continuous': {
          'min': {'numerator': 1, 'denominator': 60},
          'max': {'numerator': 1, 'denominator': 15},
        },
      };
      final value = FrameIntervalValue.fromJson(json);
      expect(value.continuous?.min.denominator, 60);
      expect(value.continuous?.max.denominator, 15);
      expect(value.discrete, null);
    });

    test('fromJson decodes stepwise type correctly', () {
      final json = {
        'stepwise': {
          'min': {'numerator': 1, 'denominator': 60},
          'max': {'numerator': 1, 'denominator': 15},
          'step': {'numerator': 1, 'denominator': 1},
        },
      };
      final value = FrameIntervalValue.fromJson(json);
      expect(value.stepwise?.min.denominator, 60);
      expect(value.stepwise?.max.denominator, 15);
      expect(value.stepwise?.step.denominator, 1);
      expect(value.discrete, null);
    });
  });
}
