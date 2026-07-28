// test/application/use_cases/set_watermark_config_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/set_watermark_config_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SetWatermarkConfigUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'setWatermarkConfig');
          expect(args['textureId'], 42);
          expect(args['text'], 'Watermark');
          expect(args['enableTimestamp'], true);
          invoked = true;
          return null;
        },
      );
      await SetWatermarkConfigUseCase(repository)(
        textureId: 42,
        text: 'Watermark',
        enableTimestamp: true,
      );
      expect(invoked, true);
    });
  });
}
