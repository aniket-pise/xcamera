// linux/src/application/use_cases/set_night_vision_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_NIGHT_VISION_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_NIGHT_VISION_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for configuring night-vision contrast enhancement filter.
   *
   * This use case activates or deactivates the ClaheEnhancer night vision contrast enhancement.
   */
  class SetNightVisionUseCase {
    public:
      /**
       * @brief Constructs a SetNightVisionUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetNightVisionUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the night vision toggle request.
       *
       * @param textureId The target texture ID.
       * @param enable True to activate ClaheEnhancer, false to deactivate.
       */
      void Execute(int64_t textureId, bool enable) {
        repository_->SetNightVision(textureId, enable);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_NIGHT_VISION_USE_CASE_H_
