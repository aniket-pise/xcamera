// linux/src/application/use_cases/resume_recording_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_RESUME_RECORDING_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_RESUME_RECORDING_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for resuming a paused H.264 video recording session.
   *
   * This use case resumes a previously paused video recording session. The
   * recording continues from where it was paused, maintaining continuity
   * in the output file.
   *
   * This operation is typically used after PauseRecordingUseCase to
   * continue capturing video without creating a new file or losing
   * previously recorded content.
   */
  class ResumeRecordingUseCase {
    public:
      /**
       * @brief Constructs a ResumeRecordingUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit ResumeRecordingUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the resume recording request.
       *
       * This method resumes the paused video recording associated with the
       * specified texture ID. The recording continues appending to the
       * existing output file.
       *
       * @param textureId The target texture ID of the recording session to resume.
       *
       * @throws CameraException if no paused recording exists for the
       *         specified texture ID, or if the resume operation fails due to
       *         system-level errors.
       */
      void Execute(int64_t textureId) {
        repository_->ResumeRecording(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_RESUME_RECORDING_USE_CASE_H_