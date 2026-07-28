// test/application/use_cases/export_dma_buf_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/application/use_cases/export_dma_buf_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('ExportDmaBufUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'exportDmaBuf');
          expect(args['textureId'], 42);
          expect(args['bufferIndex'], 1);
          invoked = true;
          return 42;
        },
      );
      await ExportDmaBufUseCase(repository)(
        textureId: 42,
        bufferIndex: 1,
      );
      expect(invoked, true);
    });
  });
}
