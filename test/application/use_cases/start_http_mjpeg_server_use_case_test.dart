// test/application/use_cases/start_http_mjpeg_server_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_http_mjpeg_server_use_case.dart';

import 'fake_camera_repository.dart';

void main() {
  group('StartHttpMjpegServerUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startHttpMjpegServer');
          expect(args['textureId'], 42);
          expect(args['port'], 8080);
          expect(args['path'], '/stream');
          invoked = true;
          return null;
        },
      );
      await StartHttpMjpegServerUseCase(repository)(
        textureId: 42,
        port: 8080,
        path: '/stream',
      );
      expect(invoked, true);
    });
  });
}
