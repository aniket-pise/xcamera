// linux/src/application/use_cases/stop_http_mjpeg_server_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_STOP_HTTP_MJPEG_SERVER_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_STOP_HTTP_MJPEG_SERVER_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for stopping the built-in HTTP MJPEG server.
   *
   * This use case shuts down the active HTTP server and disconnects all clients.
   */
  class StopHttpMjpegServerUseCase {
    public:
      /**
       * @brief Constructs a StopHttpMjpegServerUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StopHttpMjpegServerUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the stop HTTP MJPEG server request.
       *
       * @param textureId The target texture ID whose HTTP server to stop.
       */
      void Execute(int64_t textureId) {
        repository_->StopHttpMjpegServer(textureId);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_STOP_HTTP_MJPEG_SERVER_USE_CASE_H_
