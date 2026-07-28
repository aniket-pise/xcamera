// test/application/use_cases/set_camera_assist_overlays_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/set_camera_assist_overlays_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SetCameraAssistOverlaysUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'setCameraAssistOverlays');
          expect(args['textureId'], 42);
          expect(args['focusPeaking'], true);
          expect(args['zebraStripes'], false);
          invoked = true;
          return null;
        },
      );
      await SetCameraAssistOverlaysUseCase(repository)(
        textureId: 42,
        focusPeaking: true,
        zebraStripes: false,
      );
      expect(invoked, true);
    });
  });
}
