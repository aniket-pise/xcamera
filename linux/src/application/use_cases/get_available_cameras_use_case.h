// linux/src/application/use_cases/get_available_cameras_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_GET_AVAILABLE_CAMERAS_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_GET_AVAILABLE_CAMERAS_USE_CASE_H_

#include <memory>
#include <utility>
#include <vector>

#include "../../../src/domain/entities/camera_description.h"
#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for retrieving all available camera devices.
   *
   * This use case discovers and enumerates all video capture devices
   * connected to the host system. It returns detailed information about
   * each device including its system node, driver information, and
   * hardware capabilities.
   *
   * This class encapsulates the business logic for device discovery and
   * delegates the actual enumeration to the repository layer.
   */
  class GetAvailableCamerasUseCase {
    public:
      /**
       * @brief Constructs a GetAvailableCamerasUseCase instance.
       *
       * @param repository Shared pointer to the camera repository implementation.
       *                   Must not be null.
       */
      explicit GetAvailableCamerasUseCase(
        std::shared_ptr<Domain::Repositories::CameraRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the camera device enumeration.
       *
       * This method discovers and returns descriptions for all connected
       * camera devices on the system.
       *
       * @return A vector of CameraDescription objects containing detailed
       *         information about each detected camera.
       *
       * @throws CameraEnumerationException if device enumeration fails due
       *         to permission issues, driver problems, or other system-level
       *         errors.
       */
      std::vector<Domain::Entities::CameraDescription> Execute() {
        return repository_->GetAvailableCameras();
      }

    private:
      std::shared_ptr<Domain::Repositories::CameraRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_GET_AVAILABLE_CAMERAS_USE_CASE_H_