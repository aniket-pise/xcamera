// linux/src/application/use_cases/stop_motion_detection_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_STOP_MOTION_DETECTION_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_STOP_MOTION_DETECTION_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for stopping motion detection for the active stream.
   *
   * This use case disables the motion detection callback and resets motion state.
   */
  class StopMotionDetectionUseCase {
    public:
      /**
       * @brief Constructs a StopMotionDetectionUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StopMotionDetectionUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the stop motion detection request.
       *
       * @param textureId The target texture ID.
       */
      void Execute(int64_t textureId) {
        repository_->StopMotionDetection(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_STOP_MOTION_DETECTION_USE_CASE_H_
