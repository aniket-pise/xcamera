// lib/src/application/use_cases/pause_preview_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';
import 'resume_preview_use_case.dart';

/// Use case for pausing camera preview updates.
///
/// This use case temporarily suspends the rendering of camera frames to the
/// texture without stopping the underlying capture stream. The preview can be
/// resumed later with [ResumePreviewUseCase].
///
/// This is useful for scenarios where the preview needs to be temporarily
/// hidden, such as:
/// - When navigating away from the camera screen
/// - When the application goes into the background
/// - When resources need to be conserved while keeping the capture stream active
class PausePreviewUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [PausePreviewUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const PausePreviewUseCase(this.cameraRepository);

  /// Executes the pause preview request.
  ///
  /// This method pauses the rendering of camera frames to the texture
  /// associated with the specified texture ID. The capture stream continues
  /// running in the background.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to pause preview for,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the preview has been paused.
  ///
  /// Throws a [CameraUnknownException] if the texture ID is not valid.
  Future<void> call(int textureId) async {
    return await cameraRepository.pausePreview(textureId);
  }
}
