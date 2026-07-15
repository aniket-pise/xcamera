// lib/src/application/use_cases/start_recording_use_case.dart

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';
import 'stop_recording_use_case.dart';

/// Use case for starting an H.264 video recording session to a file.
///
/// This use case begins encoding and saving the video stream to a file
/// using the H.264 codec. The recording continues until [StopRecordingUseCase]
/// is called.
///
/// The recording session is associated with a specific texture ID and
/// outputs to the specified file path. The output file is finalized when
/// [StopRecordingUseCase] is invoked.
class StartRecordingUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [StartRecordingUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const StartRecordingUseCase(this.cameraRepository);

  /// Executes the start recording request.
  ///
  /// This method begins encoding the video stream associated with the
  /// specified texture ID and writes the H.264 encoded data to the
  /// specified output file.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to record from, previously
  ///   obtained from [InitializeUseCase].
  /// - [enableAudio]: Whether to capture and encode audio from the microphone.
  ///
  /// Returns a [Future] that completes when the recording has been successfully started.
  ///
  /// Throws a [CameraException] if recording fails due to:
  /// - Invalid texture ID
  /// - No active stream
  /// - Insufficient disk space
  /// - File system permissions
  /// - Encoding initialization errors
  Future<void> call(int textureId, {bool enableAudio = true}) async {
    return await cameraRepository.startRecording(textureId, enableAudio: enableAudio);
  }
}
