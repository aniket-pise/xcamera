// lib/src/application/use_cases/export_dma_buf_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

/// Use case for exporting a V4L2 buffer as a DMA-BUF file descriptor.
///
/// This use case requests the native V4L2 device via the repository to export
/// a frame memory buffer file descriptor for low-overhead zero-copy sharing
/// with external processes or GPU APIs.
class ExportDmaBufUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [ExportDmaBufUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const ExportDmaBufUseCase(this.cameraRepository);

  /// Executes the ioctl request to export a DMA-BUF file descriptor.
  ///
  /// Parameters:
  /// - [textureId]: The ID of the GPU texture mapping the camera preview.
  /// - [bufferIndex]: The index of the V4L2 video stream queue buffer to export.
  ///
  /// Returns a [Future] that completes with a valid DMA-BUF file descriptor integer.
  ///
  /// Throws a [CameraException] if the export fails.
  Future<int> call({
    required int textureId,
    required int bufferIndex,
  }) async {
    return await cameraRepository.exportDmaBuf(
      textureId: textureId,
      bufferIndex: bufferIndex,
    );
  }
}
