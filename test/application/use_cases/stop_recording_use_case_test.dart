// test/application/use_cases/stop_recording_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/stop_recording_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StopRecordingUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'stopRecording');
          expect(args['textureId'], 42);
          invoked = true;
          return 'rec.mp4';
        },
      );
      final video = await StopRecordingUseCase(repository)(42);
      expect(video, 'rec.mp4');
      expect(invoked, true);
    });
  });
}
