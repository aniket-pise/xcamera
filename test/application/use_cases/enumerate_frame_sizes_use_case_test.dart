// test/application/use_cases/enumerate_frame_sizes_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/enumerate_frame_sizes_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('EnumerateFrameSizesUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'enumerateFrameSizes');
          expect(args['deviceNode'], '/dev/video0');
          expect(args['pixelFormatBitmask'], 1);
          expect(args['deepScan'], false);
          invoked = true;
          return <FrameSize>[];
        },
      );
      await EnumerateFrameSizesUseCase(repository)(deviceNode: '/dev/video0', pixelFormatBitmask: 1);
      expect(invoked, true);
    });
  });
}
