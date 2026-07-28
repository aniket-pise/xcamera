// linux/src/application/use_cases/start_virtual_camera_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_START_VIRTUAL_CAMERA_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_START_VIRTUAL_CAMERA_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for initializing and starting streaming frame data to a V4L2 loopback virtual camera sink.
   *
   * This use case opens the specified loopback device node and writes processed stream frames to it.
   */
  class StartVirtualCameraUseCase {
    public:
      /**
       * @brief Constructs a StartVirtualCameraUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StartVirtualCameraUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the start virtual camera request.
       *
       * @param textureId The target texture ID.
       * @param deviceNode The file path of the V4L2 loopback sink node (e.g. "/dev/video2").
       * @return True if virtual camera started successfully, false otherwise.
       */
      bool Execute(int64_t textureId, const std::string& deviceNode) {
        return repository_->StartVirtualCamera(textureId, deviceNode);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_START_VIRTUAL_CAMERA_USE_CASE_H_
