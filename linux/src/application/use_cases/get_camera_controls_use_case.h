// linux/src/application/use_cases/get_camera_controls_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_GET_CAMERA_CONTROLS_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_GET_CAMERA_CONTROLS_USE_CASE_H_

#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "../../../src/domain/entities/v4l2_control.h"
#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for retrieving all available camera controls.
   *
   * This use case queries the camera device for all supported V4L2 controls,
   * such as brightness, contrast, saturation, white balance, exposure time,
   * and other camera parameters.
   *
   * The returned controls include metadata such as:
   * - Control name and description
   * - Current and default values
   * - Minimum, maximum, and step values
   * - Control type (integer, boolean, menu, etc.)
   * - Flags indicating read-only or disabled states
   *
   * This is typically used to populate a camera settings UI or to
   * inspect available controls before setting specific values.
   */
  class GetCameraControlsUseCase {
  public:
    /**
     * @brief Constructs a GetCameraControlsUseCase instance.
     *
     * @param repository Shared pointer to the camera repository implementation.
     *                   Must not be null.
     */
    explicit GetCameraControlsUseCase(
      std::shared_ptr<Domain::Repositories::CameraRepository> repository
    ) : repository_(std::move(repository)) {}

    /**
     * @brief Executes the camera controls query.
     *
     * This method retrieves all supported controls for the specified
     * camera device.
     *
     * @param deviceNode The system file path to the camera device (e.g., "/dev/video0").
     *
     * @return A vector of V4L2Control objects describing all available controls
     *         for the device.
     *
     * @throws CameraException if the device cannot be opened or the control
     *         query fails due to device disconnection or system errors.
     */
    std::vector<Domain::Entities::V4L2Control> Execute(const std::string& deviceNode) {
      return repository_->QueryControls(deviceNode);
    }

  private:
    std::shared_ptr<Domain::Repositories::CameraRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_GET_CAMERA_CONTROLS_USE_CASE_H_