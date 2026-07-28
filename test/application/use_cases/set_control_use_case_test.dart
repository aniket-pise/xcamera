// test/application/use_cases/set_control_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/set_control_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('SetControlUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'setControl');
          expect(args['deviceNode'], '/dev/video0');
          expect(args['controlId'], 123);
          expect(args['value'], 456);
          invoked = true;
          return true;
        },
      );
      await SetControlUseCase(repository)(
        deviceNode: '/dev/video0',
        controlId: 123,
        value: 456,
      );
      expect(invoked, true);
    });
  });
}
