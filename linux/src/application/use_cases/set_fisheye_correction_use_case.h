// linux/src/application/use_cases/set_fisheye_correction_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_FISHEYE_CORRECTION_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_FISHEYE_CORRECTION_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for configuring radial barrel distortion correction.
   *
   * This use case corrects barrel distortion from wide angle lenses.
   */
  class SetFisheyeCorrectionUseCase {
    public:
      /**
       * @brief Constructs a SetFisheyeCorrectionUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetFisheyeCorrectionUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the fisheye correction toggle request.
       *
       * @param textureId The target texture ID.
       * @param enable True to undistort wide angle lens barrel curved lines, false to disable.
       */
      void Execute(int64_t textureId, bool enable) {
        repository_->SetFisheyeCorrection(textureId, enable);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_FISHEYE_CORRECTION_USE_CASE_H_
