// linux/src/application/use_cases/start_motion_detection_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_START_MOTION_DETECTION_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_START_MOTION_DETECTION_USE_CASE_H_

#include <cstdint>
#include <functional>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for starting real-time pixel differencing motion detection.
   *
   * This use case registers a callback function that is invoked when motion
   * is detected on the active camera stream.
   */
  class StartMotionDetectionUseCase {
    public:
      /**
       * @brief Constructs a StartMotionDetectionUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StartMotionDetectionUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the start motion detection request.
       *
       * @param textureId The target texture ID.
       * @param threshold Sensitivity threshold between 1 and 255.
       * @param callback Callback function invoked with the calculated motion score.
       */
      void Execute(
        int64_t textureId,
        uint8_t threshold,
        std::function<void(double motionScore)> callback
      ) {
        repository_->StartMotionDetection(textureId, threshold, callback);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_START_MOTION_DETECTION_USE_CASE_H_
