// test/application/use_cases/get_supported_formats_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/get_supported_formats_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('GetSupportedFormatsUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'getSupportedFormats');
          expect(args['camera'], camera);
          invoked = true;
          return <VideoFormat>[];
        },
      );
      await GetSupportedFormatsUseCase(repository)(camera);
      expect(invoked, true);
    });
  });
}
