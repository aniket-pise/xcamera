// test/application/use_cases/start_streaming_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_streaming_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StartStreamingUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startStreaming');
          expect(args['textureId'], 42);
          expect(args['node'], '/dev/video0');
          expect(args['width'], 640);
          expect(args['height'], 480);
          expect(args['pixelFormat'], 1);
          invoked = true;
          return null;
        },
      );
      await StartStreamingUseCase(repository)(textureId: 42, node: '/dev/video0', width: 640, height: 480, pixelFormat: 1);
      expect(invoked, true);
    });
  });
}
