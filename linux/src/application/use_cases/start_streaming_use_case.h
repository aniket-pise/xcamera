// linux/src/application/use_cases/start_streaming_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_START_STREAMING_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_START_STREAMING_USE_CASE_H_

#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for starting the native V4L2 hardware capture and
   *        presentation loop.
   *
   * This use case initializes the video capture stream by opening the device
   * stream, configuring parameters (width, height, format), and spawning a
   * background thread to copy frames into the GPU texture.
   *
   * After successful execution, the camera feed is rendered to the specified
   * texture and can be displayed using Flutter texture widgets.
   */
  class StartStreamingUseCase {
    public:
      /**
       * @brief Constructs a StartStreamingUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit StartStreamingUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the start of the video capture and streaming loop.
       *
       * This method opens the camera device, configures the stream parameters,
       * and starts the background capture thread. The stream continues until
       * StopStreamingUseCase is called.
       *
       * @param deviceNode The file path to the camera device (e.g., "/dev/video0").
       * @param width The target resolution width in pixels.
       * @param height The target resolution height in pixels.
       * @param pixelFormat The FourCC format integer code.
       * @param texture The Flutter texture object to render frames to.
       * @param textureRegistrar The Flutter texture registrar for registration.
       *
       * @return true if streaming started successfully, false otherwise.
       *
       * @throws CameraException if streaming fails due to invalid parameters,
       *         device disconnection, resource allocation failures, or
       *         system-level errors.
       */
      bool Execute(
        const std::string& deviceNode,
        uint32_t width,
        uint32_t height,
        uint32_t pixelFormat,
        XCameraTexture* texture,
        FlTextureRegistrar* textureRegistrar
      ) {
        return repository_->StartStreaming(
          deviceNode,
          width,
          height,
          pixelFormat,
          texture,
          textureRegistrar
        );
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_START_STREAMING_USE_CASE_H_