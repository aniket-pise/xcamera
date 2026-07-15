// linux/src/application/use_cases/resume_preview_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_RESUME_PREVIEW_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_RESUME_PREVIEW_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for resuming camera preview updates after a pause.
   *
   * This use case resumes rendering camera frames to the texture after a
   * previous call to PausePreviewUseCase. The capture stream continues
   * running during the pause, so preview updates resume immediately.
   *
   * This is typically used when the preview needs to be shown again after
   * being temporarily hidden, such as when navigating back to the camera
   * screen or when the application regains focus.
   */
  class ResumePreviewUseCase {
    public:
      /**
       * @brief Constructs a ResumePreviewUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit ResumePreviewUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the resume preview request.
       *
       * This method resumes rendering camera frames to the texture associated
       * with the specified texture ID.
       *
       * @param textureId The target texture ID to resume preview for.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID or system-level errors.
       */
      void Execute(int64_t textureId) {
        repository_->ResumePreview(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_RESUME_PREVIEW_USE_CASE_H_
