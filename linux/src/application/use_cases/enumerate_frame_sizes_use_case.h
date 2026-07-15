// linux/src/application/use_cases/enumerate_frame_sizes_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_ENUMERATE_FRAME_SIZES_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_ENUMERATE_FRAME_SIZES_USE_CASE_H_

#include <linux/videodev2.h>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for enumerating supported frame sizes on a camera device.
   *
   * This use case queries the camera device for all supported frame sizes
   * (resolutions) for a specific pixel format. The returned sizes may be
   * discrete values, continuous ranges, or stepwise ranges depending on
   * the device's capabilities.
   *
   * This class encapsulates the business logic for frame size enumeration
   * and delegates the actual device communication to the repository layer.
   */
  class EnumerateFrameSizesUseCase {
    public:
      /**
       * @brief Constructs an EnumerateFrameSizesUseCase instance.
       *
       * @param repository Shared pointer to the camera repository implementation.
       *                   Must not be null.
       */
      explicit EnumerateFrameSizesUseCase(
        std::shared_ptr<Domain::Repositories::CameraRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the frame size enumeration for a camera device.
       *
       * This method queries the camera device for all frame sizes supported
       * by the specified pixel format.
       *
       * @param deviceNode The system file path to the camera device
       *                   (e.g., "/dev/video0").
       * @param pixelFormat The FourCC format specifier code.
       *
       * @return A vector of v4l2_frmsizeenum structures describing the supported
       *         frame sizes for the specified format.
       *
       * @throws CameraException if the device query fails or the device is
       *         disconnected.
       */
      std::vector<v4l2_frmsizeenum> Execute(
        const std::string& deviceNode,
        uint32_t pixelFormat
      ) {
        return repository_->EnumerateFrameSizes(
          deviceNode,
          pixelFormat
        );
      }

    private:
      std::shared_ptr<Domain::Repositories::CameraRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_ENUMERATE_FRAME_SIZES_USE_CASE_H_