// test/application/use_cases/get_supported_controls_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/get_supported_controls_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('GetSupportedControlsUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'getSupportedControls');
          expect(args['deviceNode'], '/dev/video0');
          invoked = true;
          return <V4L2Control>[];
        },
      );
      await GetSupportedControlsUseCase(repository)('/dev/video0');
      expect(invoked, true);
    });
  });
}
