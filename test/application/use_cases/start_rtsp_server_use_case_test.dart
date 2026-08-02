// test/application/use_cases/start_rtsp_server_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_rtsp_server_use_case.dart';

import 'fake_camera_repository.dart';

void main() {
  group('StartRtspServerUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startRtspServer');
          expect(args['textureId'], 42);
          expect(args['port'], 8554);
          expect(args['path'], '/live');
          invoked = true;
          return null;
        },
      );
      await StartRtspServerUseCase(repository)(
        textureId: 42,
        port: 8554,
        path: '/live',
      );
      expect(invoked, true);
    });
  });
}
