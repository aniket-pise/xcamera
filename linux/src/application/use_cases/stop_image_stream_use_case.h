// linux/src/application/use_cases/stop_image_stream_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_STOP_IMAGE_STREAM_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_STOP_IMAGE_STREAM_USE_CASE_H_

#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for stopping raw image streaming.
   *
   * This use case stops the continuous image streaming from the camera
   * that was previously started with StartImageStreamUseCase.
   *
   * Stopping the image stream conserves resources and prevents unnecessary
   * frame processing when the application no longer needs raw image data.
   * The camera continues to function for other operations like video
   * recording or preview streaming.
   */
  class StopImageStreamUseCase {
    public:
      /**
       * @brief Constructs a StopImageStreamUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StopImageStreamUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the stop of the image stream.
       *
       * This method stops the image stream associated with the specified
       * texture ID. The callback provided in StartImageStreamUseCase will
       * no longer be invoked after this call.
       *
       * @param textureId The target texture ID to stop image streaming for.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID or system-level errors.
       */
      void Execute(int64_t textureId) {
        repository_->StopImageStream(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_STOP_IMAGE_STREAM_USE_CASE_H_