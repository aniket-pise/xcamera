// linux/src/application/use_cases/start_image_stream_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_START_IMAGE_STREAM_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_START_IMAGE_STREAM_USE_CASE_H_

#include <functional>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for starting raw image streaming.
   *
   * This use case initiates continuous image streaming from the camera,
   * delivering raw image frames to the provided callback function.
   *
   * Unlike video streaming which renders to a texture, image streaming
   * provides raw pixel data that can be processed, analyzed, or saved
   * without GPU involvement.
   *
   * This is typically used for:
   * - Image processing and computer vision tasks
   * - Frame analysis and object detection
   * - Capturing frames for further encoding
   */
  class StartImageStreamUseCase {
    public:
      /**
       * @brief Constructs a StartImageStreamUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StartImageStreamUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the start of the image stream.
       *
       * This method begins delivering raw image frames from the camera
       * to the specified callback function.
       *
       * @param textureId The target texture ID to stream images from.
       * @param callback The function to call with each image frame.
       *                 Receives raw pixel data (RGBA), width, and height.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID, device disconnection, or system-level errors.
       */
      void Execute(
        int64_t textureId,
        std::function<void(
          const uint8_t* bytes,
          uint32_t width,
          uint32_t height,
          int64_t timestampUs,
          uintptr_t nativeBufferAddress
        )> callback
      ) {
        repository_->StartImageStream(textureId, callback);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_START_IMAGE_STREAM_USE_CASE_H_