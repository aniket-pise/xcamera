// lib/src/application/use_cases/resume_preview_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';
import 'pause_preview_use_case.dart';

/// Use case for resuming camera preview updates after a pause.
///
/// This use case resumes rendering camera frames to the texture after a
/// previous call to [PausePreviewUseCase]. The capture stream continues
/// running during the pause, so preview updates resume immediately.
///
/// This is typically used when the preview needs to be shown again after
/// being temporarily hidden, such as when navigating back to the camera
/// screen or when the application regains focus.
class ResumePreviewUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [ResumePreviewUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const ResumePreviewUseCase(this.cameraRepository);

  /// Executes the resume preview request.
  ///
  /// This method resumes rendering camera frames to the texture associated
  /// with the specified texture ID.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to resume preview for,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the preview has been resumed.
  ///
  /// Throws a [CameraUnknownException] if the texture ID is not valid.
  Future<void> call(int textureId) async {
    return await cameraRepository.resumePreview(textureId);
  }
}
