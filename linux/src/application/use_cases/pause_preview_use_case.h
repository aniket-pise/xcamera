// linux/src/application/use_cases/pause_preview_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_PAUSE_PREVIEW_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_PAUSE_PREVIEW_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for pausing camera preview updates.
   *
   * This use case temporarily suspends the rendering of camera frames to the
   * texture without stopping the underlying capture stream. The preview can be
   * resumed later with ResumePreviewUseCase.
   *
   * This is useful for scenarios where the preview needs to be temporarily
   * hidden, such as:
   * - When navigating away from the camera screen
   * - When the application goes into the background
   * - When resources need to be conserved while keeping the capture stream active
   */
  class PausePreviewUseCase {
    public:
      /**
       * @brief Constructs a PausePreviewUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit PausePreviewUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the pause preview request.
       *
       * This method pauses the rendering of camera frames to the texture
       * associated with the specified texture ID. The capture stream continues
       * running in the background.
       *
       * @param textureId The target texture ID to pause preview for.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID or system-level errors.
       */
      void Execute(int64_t textureId) {
        repository_->PausePreview(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_PAUSE_PREVIEW_USE_CASE_H_