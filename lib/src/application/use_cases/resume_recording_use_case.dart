// lib/src/application/use_cases/resume_recording_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';
import 'pause_recording_use_case.dart';

/// Use case for resuming a paused H.264 video recording session.
///
/// This use case resumes a previously paused video recording session. The
/// recording continues from where it was paused, maintaining continuity
/// in the output file.
///
/// This operation is typically used after [PauseRecordingUseCase] to
/// continue capturing video without creating a new file or losing
/// previously recorded content.
class ResumeRecordingUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [ResumeRecordingUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const ResumeRecordingUseCase(this.cameraRepository);

  /// Executes the resume recording request.
  ///
  /// This method resumes the paused video recording associated with the
  /// specified texture ID. The recording continues appending to the
  /// existing output file.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID of the recording session to
  ///   resume, previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the recording has been resumed.
  ///
  /// Throws a [CameraException] if no paused recording exists for the
  /// specified texture ID, or if the resume operation fails due to
  /// system-level errors.
  Future<void> call(int textureId) async {
    return await cameraRepository.resumeRecording(textureId);
  }
}
