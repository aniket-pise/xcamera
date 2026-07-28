// test/application/use_cases/stop_motion_detection_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/stop_motion_detection_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StopMotionDetectionUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'stopMotionDetection');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await StopMotionDetectionUseCase(repository)(textureId: 42);
      expect(invoked, true);
    });
  });
}
