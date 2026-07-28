// linux/src/application/use_cases/set_digital_zoom_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_DIGITAL_ZOOM_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_DIGITAL_ZOOM_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for configuring digital zoom level and pan offsets.
   *
   * This use case sets the digital zoom factor and coordinate offsets for panning.
   */
  class SetDigitalZoomUseCase {
    public:
      /**
       * @brief Constructs a SetDigitalZoomUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetDigitalZoomUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the digital zoom config request.
       *
       * @param textureId The target texture ID.
       * @param zoom Zoom multiplier level (1.0x to 8.0x).
       * @param panX Horizontal pan offset from -1.0 to 1.0.
       * @param panY Vertical pan offset from -1.0 to 1.0.
       */
      void Execute(int64_t textureId, double zoom, double panX, double panY) {
        repository_->SetDigitalZoom(textureId, zoom, panX, panY);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_DIGITAL_ZOOM_USE_CASE_H_
