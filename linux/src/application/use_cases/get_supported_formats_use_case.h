// linux/src/application/use_cases/get_supported_formats_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_GET_SUPPORTED_FORMATS_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_GET_SUPPORTED_FORMATS_USE_CASE_H_

#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "../../../src/domain/entities/video_format.h"
#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for retrieving supported video formats from a camera device.
   *
   * This use case queries the camera device for all supported video formats,
   * including pixel formats, resolutions, and frame rates. The returned
   * list represents the complete format capabilities of the device.
   *
   * This class encapsulates the business logic for format discovery and
   * delegates the actual device communication to the repository layer.
   */
  class GetSupportedFormatsUseCase {
    public:
      /**
       * @brief Constructs a GetSupportedFormatsUseCase instance.
       *
       * @param repository Shared pointer to the camera repository implementation.
       *                   Must not be null.
       */
      explicit GetSupportedFormatsUseCase(
        std::shared_ptr<Domain::Repositories::CameraRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the format query for a camera device.
       *
       * This method retrieves all supported video formats for the specified
       * camera device node.
       *
       * @param deviceNode The system file path to the camera device
       *                   (e.g., "/dev/video0").
       *
       * @return A vector of VideoFormat objects describing the supported
       *         format combinations for the device.
       *
       * @throws CameraException if the format query fails due to device
       *         disconnection, driver issues, or other system-level errors.
       */
      std::vector<Domain::Entities::VideoFormat> Execute(
        const std::string& deviceNode
      ) {
        return repository_->GetSupportedFormats(deviceNode);
      }

    private:
      std::shared_ptr<Domain::Repositories::CameraRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_GET_SUPPORTED_FORMATS_USE_CASE_H_