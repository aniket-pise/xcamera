// test/domain/value_objects/resolution_preset_extensions_test.dart

import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/presentation/controller/camera_controller.dart';

void main() {
  group('ResolutionPresetExtensions', () {
    test('targetSize maps correctly', () {
      expect(ResolutionPreset.low.targetSize, const Size(320, 240));
      expect(ResolutionPreset.medium.targetSize, const Size(640, 480));
      expect(ResolutionPreset.high.targetSize, const Size(1280, 720));
      expect(ResolutionPreset.veryHigh.targetSize, const Size(1920, 1080));
      expect(ResolutionPreset.ultraHigh.targetSize, const Size(3840, 2160));
      expect(ResolutionPreset.max.targetSize, null);
    });

    test('findClosestSize returns default size when list is empty', () {
      expect(
        ResolutionPreset.medium.findClosestSize([]),
        const Size(640, 480),
      );
    });

    test('findClosestSize resolves ResolutionPreset.max to the largest area size', () {
      final sizes = [
        const Size(640, 480),
        const Size(1920, 1080),
        const Size(1280, 720),
      ];
      expect(ResolutionPreset.max.findClosestSize(sizes), const Size(1920, 1080));
    });

    test('findClosestSize resolves closest size to preset target size', () {
      final sizes = [
        const Size(300, 200),
        const Size(700, 500),
        const Size(1280, 720),
      ];
      // Target for ResolutionPreset.medium is 640x480.
      // diff(300x200) = (640-300).abs() + (480-200).abs() = 340 + 280 = 620
      // diff(700x500) = (640-700).abs() + (480-500).abs() = 60 + 20 = 80
      // diff(1280x720) = (1280-640).abs() + (720-480).abs() = 640 + 240 = 880
      // Therefore, 700x500 is closest.
      expect(ResolutionPreset.medium.findClosestSize(sizes), const Size(700, 500));
    });

    test('megapixels calculates correctly', () {
      expect(ResolutionPreset.low.megapixels, closeTo(0.0768, 0.0001));
      expect(ResolutionPreset.medium.megapixels, closeTo(0.3072, 0.0001));
      expect(ResolutionPreset.high.megapixels, closeTo(0.9216, 0.0001));
      expect(ResolutionPreset.max.megapixels, 0.0);
    });

    test('aspectRatio calculates correctly', () {
      expect(ResolutionPreset.low.aspectRatio, closeTo(4 / 3, 0.001));
      expect(ResolutionPreset.high.aspectRatio, closeTo(16 / 9, 0.001));
      expect(ResolutionPreset.max.aspectRatio, closeTo(16 / 9, 0.001));
    });
  });
}
