// test/application/use_cases/start_image_stream_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_image_stream_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StartImageStreamUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startImageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await StartImageStreamUseCase(repository)(42);
      expect(invoked, true);
    });
  });
}
