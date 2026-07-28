// test/application/use_cases/get_image_stream_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/get_image_stream_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('GetImageStreamUseCase', () {
    test('delegates correct method', () {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'imageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return const Stream<CameraImage>.empty();
        },
      );
      final stream = GetImageStreamUseCase(repository)(42);
      expect(invoked, true);
      expect(stream, isA<Stream<CameraImage>>());
    });
  });
}
