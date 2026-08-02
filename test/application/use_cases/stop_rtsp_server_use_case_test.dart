// test/application/use_cases/stop_rtsp_server_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/stop_rtsp_server_use_case.dart';

import 'fake_camera_repository.dart';

void main() {
  group('StopRtspServerUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'stopRtspServer');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await StopRtspServerUseCase(repository)(42);
      expect(invoked, true);
    });
  });
}
