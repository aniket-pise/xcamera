// linux/src/application/use_cases/stop_virtual_camera_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_STOP_VIRTUAL_CAMERA_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_STOP_VIRTUAL_CAMERA_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for stopping virtual camera sink streaming.
   *
   * This use case closes the active virtual camera loopback file descriptor.
   */
  class StopVirtualCameraUseCase {
    public:
      /**
       * @brief Constructs a StopVirtualCameraUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StopVirtualCameraUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the stop virtual camera request.
       *
       * @param textureId The target texture ID.
       */
      void Execute(int64_t textureId) {
        repository_->StopVirtualCamera(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_STOP_VIRTUAL_CAMERA_USE_CASE_H_
