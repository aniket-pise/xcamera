// test/application/use_cases/take_picture_use_case_test.dart

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/take_picture_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('TakePictureUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'takePicture');
          expect(args['textureId'], 42);
          invoked = true;
          return XFile('photo.png');
        },
      );
      final photo = await TakePictureUseCase(repository)(42);
      expect(photo.path, 'photo.png');
      expect(invoked, true);
    });
  });
}
