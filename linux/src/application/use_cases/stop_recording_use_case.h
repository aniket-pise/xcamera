// linux/src/application/use_cases/stop_recording_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_STOP_RECORDING_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_STOP_RECORDING_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for stopping an active H.264 video recording session.
   *
   * This use case finalizes and stops an ongoing video recording session.
   * The output file is closed and made available for playback or further
   * processing after this operation completes.
   *
   * This operation should be called when the recording is complete and
   * the video file needs to be saved and closed properly.
   */
  class StopRecordingUseCase {
    public:
      /**
       * @brief Constructs a StopRecordingUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StopRecordingUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the stop recording request.
       *
       * This method finalizes the video recording associated with the
       * specified texture ID. The output file is closed, the recording
       * session is terminated, and the file path of the recorded video
       * is returned.
       *
       * @param textureId The target texture ID of the recording session to stop.
       *
       * @return The file path of the recorded video when the recording has
       *         been stopped and finalized.
       *
       * @throws CameraException if no active recording exists for the
       *         specified texture ID, or if the stop operation fails due to
       *         system-level errors.
       */
      std::string Execute(int64_t textureId) {
        return repository_->StopRecording(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_STOP_RECORDING_USE_CASE_H_