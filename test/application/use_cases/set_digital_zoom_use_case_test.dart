// test/application/use_cases/set_digital_zoom_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/set_digital_zoom_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SetDigitalZoomUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'setDigitalZoom');
          expect(args['textureId'], 42);
          expect(args['zoom'], 2.0);
          expect(args['panX'], 0.5);
          expect(args['panY'], -0.5);
          invoked = true;
          return null;
        },
      );
      await SetDigitalZoomUseCase(repository)(
        textureId: 42,
        zoom: 2.0,
        panX: 0.5,
        panY: -0.5,
      );
      expect(invoked, true);
    });
  });
}
