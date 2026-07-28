// test/application/use_cases/enumerate_frame_intervals_use_case_test.dart

import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/enumerate_frame_intervals_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('EnumerateFrameIntervalsUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'enumerateFrameIntervals');
          expect(args['deviceNode'], '/dev/video0');
          expect(args['pixelFormatBitmask'], 1);
          expect(args['frameSize'], const Size(640, 480));
          invoked = true;
          return <FrameInterval>[];
        },
      );
      await EnumerateFrameIntervalsUseCase(repository)(deviceNode: '/dev/video0', pixelFormatBitmask: 1, frameSize: const Size(640, 480));
      expect(invoked, true);
    });
  });
}
