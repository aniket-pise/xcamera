// test/application/use_cases/set_rotation_and_mirror_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/set_rotation_and_mirror_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SetRotationAndMirrorUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'setRotationAndMirror');
          expect(args['textureId'], 42);
          expect(args['rotation'], 90);
          expect(args['mirror'], true);
          invoked = true;
          return null;
        },
      );
      await SetRotationAndMirrorUseCase(repository)(
        textureId: 42,
        rotation: 90,
        mirror: true,
      );
      expect(invoked, true);
    });
  });
}
