// lib/src/application/use_cases/take_picture_use_case.dart

import 'package:cross_file/cross_file.dart';

import '../../core/errors/camera_exception.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for capturing a still snapshot frame from the active camera stream.
///
/// This use case captures the current frame from the video stream and encodes
/// it as a PNG image. The capture operation synchronizes with the texture mutex
/// to ensure a consistent frame is captured.
///
/// The resulting image file is returned as a cross-platform [XFile] object,
/// which can be used for displaying, sharing, or saving the captured photo.
class TakePictureUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [TakePictureUseCase] instance.
  ///
  /// The [cameraRepository] parameter is required and must be a valid
  /// [CameraRepository] implementation.
  const TakePictureUseCase(this.cameraRepository);

  /// Executes the snapshot photo capture.
  ///
  /// This method captures the current frame from the video stream associated
  /// with the specified texture ID and encodes it as a PNG image.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID to capture from, previously
  ///   obtained from [InitializeUseCase].
  ///
  /// Returns a [Future] that completes with a cross-platform [XFile] object
  /// pointing to the saved PNG image file. The file is temporary and should
  /// be moved or copied if persistence is required.
  ///
  /// Throws a [CameraException] if the capture fails due to:
  /// - Invalid texture ID
  /// - No active stream
  /// - Encoding errors
  /// - File system issues
  Future<XFile> call(int textureId) async {
    return await cameraRepository.takePicture(textureId);
  }
}
