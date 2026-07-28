// lib/src/application/use_cases/get_performance_metrics_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/performance_metrics.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for retrieving live performance metrics of a stream.
///
/// This use case queries the camera repository for diagnostic metrics of the
/// active texture stream, including actual FPS, latency, bitrate, and dropped frames.
class GetPerformanceMetricsUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [GetPerformanceMetricsUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const GetPerformanceMetricsUseCase(this.cameraRepository);

  /// Executes the request to pull live performance metrics for the stream.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  ///
  /// Returns a [Future] that completes with a [PerformanceMetrics] entity.
  ///
  /// Throws a [CameraException] if the metrics query fails.
  Future<PerformanceMetrics> call(int textureId) async {
    return await cameraRepository.getPerformanceMetrics(textureId);
  }
}
