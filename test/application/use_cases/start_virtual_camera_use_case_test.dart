// test/application/use_cases/start_virtual_camera_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/start_virtual_camera_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('StartVirtualCameraUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startVirtualCamera');
          expect(args['textureId'], 42);
          expect(args['deviceNode'], '/dev/video10');
          invoked = true;
          return true;
        },
      );
      await StartVirtualCameraUseCase(repository)(
        textureId: 42,
        deviceNode: '/dev/video10',
      );
      expect(invoked, true);
    });
  });
}
