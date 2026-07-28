// linux/src/application/use_cases/save_pre_roll_video_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SAVE_PRE_ROLL_VIDEO_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SAVE_PRE_ROLL_VIDEO_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for saving circular pre-roll video buffer to a specified output file path.
   *
   * This use case extracts buffered frames from the active stream's pre-roll ring buffer
   * and packages them into an MP4 file.
   */
  class SavePreRollVideoUseCase {
    public:
      /**
       * @brief Constructs a SavePreRollVideoUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SavePreRollVideoUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the pre-roll save request.
       *
       * @param textureId The target texture ID.
       * @param outputPath Output path to save the pre-roll MP4 file.
       * @param durationSeconds Duration of video to save in seconds.
       * @return Path to the saved video file or empty string on failure.
       */
      std::string Execute(
        int64_t textureId,
        const std::string& outputPath,
        uint32_t durationSeconds
      ) {
        return repository_->SavePreRollVideo(textureId, outputPath, durationSeconds);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SAVE_PRE_ROLL_VIDEO_USE_CASE_H_
