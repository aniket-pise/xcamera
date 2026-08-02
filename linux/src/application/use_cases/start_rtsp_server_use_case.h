// linux/src/application/use_cases/start_rtsp_server_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_START_RTSP_SERVER_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_START_RTSP_SERVER_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for starting the built-in RTSP server.
   *
   * This use case launches the built-in RTSP streaming server to serve
   * the video stream from the specified texture ID to network clients.
   */
  class StartRtspServerUseCase {
    public:
      /**
       * @brief Constructs a StartRtspServerUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StartRtspServerUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the start RTSP server request.
       *
       * @param textureId The target texture ID of the stream to broadcast.
       * @param port The port number for the server to listen on.
       * @param path The endpoint path for the stream.
       *
       * @return true if the server started successfully, false otherwise.
       */
      bool Execute(int64_t textureId, int port, const std::string &path) {
        return repository_->StartRtspServer(textureId, port, path);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_START_RTSP_SERVER_USE_CASE_H_
