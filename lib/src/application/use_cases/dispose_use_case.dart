// lib/src/application/use_cases/dispose_use_case.dart

import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for disposing camera hardware resources and unregistering the
/// GPU texture.
///
/// This use case encapsulates the logic for cleaning up native stream
/// allocations and freeing any mapped double buffers in memory. It serves
/// as the application layer's interface for releasing camera resources
/// that are no longer needed.
///
/// This operation is typically performed when:
/// - The camera preview widget is disposed
/// - The application is navigating away from the camera screen
/// - The camera session is being terminated
class DisposeUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [DisposeUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const DisposeUseCase(this.cameraRepository);

  /// Executes the camera and texture disposal.
  ///
  /// This method releases all native resources associated with the specified
  /// texture ID, including GPU memory, native buffers, and device handles.
  /// After disposal, the texture ID becomes invalid and should not be used
  /// for further operations.
  ///
  /// Parameters:
  /// - [textureId]: The unique identifier of the texture to be disposed,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the disposal process is finished.
  /// Any errors encountered during disposal are propagated to the caller.
  Future<void> call(int textureId) async {
    return await cameraRepository.dispose(textureId);
  }
}
