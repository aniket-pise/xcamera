// linux/src/application/use_cases/set_camera_assist_overlays_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_CAMERA_ASSIST_OVERLAYS_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_CAMERA_ASSIST_OVERLAYS_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for configuring real-time camera assist overlays (Focus Peaking / Zebra Stripes).
   *
   * This use case enables focus peakingcyan outlines and diagonal zebra stripes on overexposed pixels.
   */
  class SetCameraAssistOverlaysUseCase {
    public:
      /**
       * @brief Constructs a SetCameraAssistOverlaysUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetCameraAssistOverlaysUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the camera assist overlays config request.
       *
       * @param textureId The target texture ID.
       * @param focusPeaking True to draw focus peaking cyan outlines.
       * @param zebraStripes True to overlay moving diagonal stripes on overexposed pixels.
       */
      void Execute(int64_t textureId, bool focusPeaking, bool zebraStripes) {
        repository_->SetCameraAssistOverlays(textureId, focusPeaking, zebraStripes);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_CAMERA_ASSIST_OVERLAYS_USE_CASE_H_
