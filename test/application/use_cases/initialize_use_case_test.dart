// test/application/use_cases/initialize_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/initialize_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('InitializeUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'initialize');
          expect(args['camera'], camera);
          invoked = true;
          return 42;
        },
      );
      final textureId = await InitializeUseCase(repository)(camera);
      expect(textureId, 42);
      expect(invoked, true);
    });
  });
}
