// lib/src/application/use_cases/stop_recording_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for stopping an active H.264 video recording session.
///
/// This use case finalizes and stops an ongoing video recording session.
/// The output file is closed and made available for playback or further
/// processing after this operation completes.
///
/// This operation should be called when the recording is complete and
/// the video file needs to be saved and closed properly.
class StopRecordingUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StopRecordingUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StopRecordingUseCase(this.cameraRepository);

  /// Executes the stop recording request.
  ///
  /// This method finalizes the video recording associated with the
  /// specified texture ID. The output file is closed, the recording
  /// session is terminated, and the file path of the recorded video
  /// is returned.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID of the recording session to stop,
  ///   previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes with the file path of the recorded
  /// video when the recording has been stopped and finalized. The file
  /// is ready for playback or further processing.
  ///
  /// Throws a [CameraException] if no active recording exists for the
  /// specified texture ID, or if the stop operation fails due to
  /// system-level errors.
  Future<String> call(int textureId) async {
    return await cameraRepository.stopRecording(textureId);
  }
}
