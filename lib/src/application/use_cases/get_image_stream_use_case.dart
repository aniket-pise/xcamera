// lib/src/application/use_cases/get_image_stream_use_case.dart

import '../../domain/entities/camera_image.dart';
import '../../domain/repositories/camera_repository.dart';

import 'initialize_use_case.dart';

/// Use case for retrieving the camera image stream.
///
/// This use case returns a [Stream] of [CameraImage] frames captured
/// by the camera device associated with the specified texture ID.
///
/// This is used to listen to raw camera frames in the application.
class GetImageStreamUseCase {
  /// The repository interface to communicate with the system camera service.
  final CameraRepository cameraRepository;

  /// Creates a [GetImageStreamUseCase] instance.
  const GetImageStreamUseCase(this.cameraRepository);

  /// Executes the retrieval of the camera image stream.
  ///
  /// Parameters:
  /// - [textureId]: The target texture ID, previously obtained from [InitializeUseCase].
  ///
  /// Returns a [Stream] of [CameraImage] objects.
  Stream<CameraImage> call(int textureId) {
    return cameraRepository.imageStream(textureId);
  }
}
