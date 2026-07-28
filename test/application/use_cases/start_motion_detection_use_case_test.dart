// test/application/use_cases/start_motion_detection_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_motion_detection_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StartMotionDetectionUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startMotionDetection');
          expect(args['textureId'], 42);
          expect(args['threshold'], 30);
          invoked = true;
          return null;
        },
      );
      await StartMotionDetectionUseCase(repository)(
        textureId: 42,
        threshold: 30,
      );
      expect(invoked, true);
    });
  });
}
