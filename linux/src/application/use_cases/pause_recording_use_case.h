// linux/src/application/use_cases/pause_recording_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_PAUSE_RECORDING_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_PAUSE_RECORDING_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for pausing an active H.264 video recording session.
   *
   * This use case temporarily suspends an ongoing video recording without
   * finalizing the output file. The recording can be resumed later using
   * ResumeRecordingUseCase.
   *
   * Pausing is useful for scenarios where recording needs to be temporarily
   * interrupted, such as during app backgrounding or when the user needs
   * to briefly stop capture without losing the current recording session.
   */
  class PauseRecordingUseCase {
    public:
      /**
       * @brief Constructs a PauseRecordingUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit PauseRecordingUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the pause recording request.
       *
       * This method pauses the active video recording associated with the
       * specified texture ID. The recording session remains active and can
       * be resumed with ResumeRecordingUseCase.
       *
       * @param textureId The target texture ID of the recording session to pause.
       *
       * @throws CameraException if no active recording exists for the
       *         specified texture ID, or if the pause operation fails due to
       *         system-level errors.
       */
      void Execute(int64_t textureId) {
        repository_->PauseRecording(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_PAUSE_RECORDING_USE_CASE_H_