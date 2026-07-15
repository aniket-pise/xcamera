// linux/src/application/use_cases/start_recording_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_START_RECORDING_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_START_RECORDING_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for starting an H.264 video recording session to a file.
   *
   * This use case begins encoding and saving the video stream to a file
   * using the H.264 codec. The recording continues until StopRecordingUseCase
   * is called.
   *
   * The recording session is associated with a specific texture ID and
   * outputs to a temporary file path. The output file is finalized when
   * StopRecordingUseCase is invoked.
   */
  class StartRecordingUseCase {
    public:
      /**
       * @brief Constructs a StartRecordingUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StartRecordingUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the start recording request.
       *
       * This method begins encoding the video stream associated with the
       * specified texture ID and writes the H.264 encoded data to a
       * temporary output file.
       *
       * @param textureId The target texture ID to record from.
       * @param enableAudio Whether to capture and encode audio from the microphone.
       *
       * @return true if recording started successfully, false otherwise.
       *
       * @throws CameraException if recording fails due to invalid texture ID,
       *         no active stream, insufficient disk space, file system
       *         permissions, or encoding initialization errors.
       */
      bool Execute(int64_t textureId, bool enableAudio) {
        return repository_->StartRecording(textureId, enableAudio);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_START_RECORDING_USE_CASE_H_