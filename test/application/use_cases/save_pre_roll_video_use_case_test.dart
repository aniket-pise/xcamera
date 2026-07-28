// test/application/use_cases/save_pre_roll_video_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/save_pre_roll_video_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SavePreRollVideoUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'savePreRollVideo');
          expect(args['textureId'], 42);
          expect(args['outputPath'], '/tmp/video.mp4');
          expect(args['duration'], const Duration(seconds: 10));
          invoked = true;
          return null;
        },
      );
      await SavePreRollVideoUseCase(repository)(
        textureId: 42,
        outputPath: '/tmp/video.mp4',
        duration: const Duration(seconds: 10),
      );
      expect(invoked, true);
    });
  });
}
