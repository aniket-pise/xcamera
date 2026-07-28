// test/application/use_cases/get_performance_metrics_use_case_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/get_performance_metrics_use_case.dart';
import 'fake_camera_repository.dart';

void main() {
  group('GetPerformanceMetricsUseCase', () {
    test('delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'getPerformanceMetrics');
          expect(args['textureId'], 42);
          invoked = true;
          return const PerformanceMetrics(
            textureId: 42,
            fps: 30.0,
            latencyMs: 5.0,
            bitrateKbps: 2000,
            droppedFrames: 0,
            frameWidth: 1280,
            frameHeight: 720,
          );
        },
      );
      await GetPerformanceMetricsUseCase(repository)(42);
      expect(invoked, true);
    });
  });
}
