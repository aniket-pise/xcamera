// test/application/use_cases/start_recording_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_recording_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StartRecordingUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startRecording');
          expect(args['textureId'], 42);
          expect(args['enableAudio'], true);
          invoked = true;
          return null;
        },
      );
      await StartRecordingUseCase(repository)(42, enableAudio: true);
      expect(invoked, true);
    });
  });
}
