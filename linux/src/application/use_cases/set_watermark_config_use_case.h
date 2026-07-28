// linux/src/application/use_cases/set_watermark_config_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_WATERMARK_CONFIG_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_WATERMARK_CONFIG_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for setting watermark configuration parameters.
   *
   * This use case sets the watermark text and decides if the OSD timestamp should be overlaid on frames.
   */
  class SetWatermarkConfigUseCase {
    public:
      /**
       * @brief Constructs a SetWatermarkConfigUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetWatermarkConfigUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the watermark config request.
       *
       * @param textureId The target texture ID.
       * @param text Text to display as a watermark overlay.
       * @param enableTimestamp True to burn timestamp, false to disable.
       */
      void Execute(int64_t textureId, const std::string& text, bool enableTimestamp) {
        repository_->SetWatermarkConfig(textureId, text, enableTimestamp);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_WATERMARK_CONFIG_USE_CASE_H_
