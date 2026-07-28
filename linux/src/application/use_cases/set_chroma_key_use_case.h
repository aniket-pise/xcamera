// linux/src/application/use_cases/set_chroma_key_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_CHROMA_KEY_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_CHROMA_KEY_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for configuring chroma key green screen background removal filter.
   *
   * This use case replaces green screen background pixels with transparency.
   */
  class SetChromaKeyUseCase {
    public:
      /**
       * @brief Constructs a SetChromaKeyUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetChromaKeyUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the chroma key toggle request.
       *
       * @param textureId The target texture ID.
       * @param enable True to replace green pixels with transparency, false to disable.
       */
      void Execute(int64_t textureId, bool enable) {
        repository_->SetChromaKey(textureId, enable);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_CHROMA_KEY_USE_CASE_H_
