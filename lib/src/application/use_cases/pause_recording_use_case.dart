// lib/src/application/use_cases/pause_recording_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';
import 'resume_recording_use_case.dart';

/// Use case for pausing an active H.264 video recording session.
///
/// This use case temporarily suspends an ongoing video recording without
/// finalizing the output file. The recording can be resumed later using
/// [ResumeRecordingUseCase].
///
/// Pausing is useful for scenarios where recording needs to be temporarily
/// interrupted, such as during app backgrounding or when the user needs
/// to briefly stop capture without losing the current recording session.
class PauseRecordingUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [PauseRecordingUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const PauseRecordingUseCase(this.cameraRepository);

  /// Executes the pause recording request.
  ///
  /// This method pauses the active video recording associated with the
  /// specified texture ID. The recording session remains active and can
  /// be resumed with [ResumeRecordingUseCase].
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID of the recording session to pause,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes when the recording has been paused.
  ///
  /// Throws a [CameraException] if no active recording exists for the
  /// specified texture ID, or if the pause operation fails due to
  /// system-level errors.
  Future<void> call(int textureId) async {
    return await cameraRepository.pauseRecording(textureId);
  }
}
