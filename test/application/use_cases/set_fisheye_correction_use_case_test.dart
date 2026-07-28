// test/application/use_cases/set_fisheye_correction_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/set_fisheye_correction_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SetFisheyeCorrectionUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'setFisheyeCorrection');
          expect(args['textureId'], 42);
          expect(args['enable'], true);
          invoked = true;
          return null;
        },
      );
      await SetFisheyeCorrectionUseCase(repository)(
        textureId: 42,
        enable: true,
      );
      expect(invoked, true);
    });
  });
}
