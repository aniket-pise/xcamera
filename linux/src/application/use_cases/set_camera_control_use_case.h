// linux/src/application/use_cases/set_camera_control_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_CAMERA_CONTROL_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_CAMERA_CONTROL_USE_CASE_H_

#include <memory>
#include <string>
#include <utility>

#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for setting a camera control parameter (e.g., brightness, contrast).
   *
   * This use case allows the application to adjust camera controls such as
   * brightness, contrast, saturation, white balance, exposure time, or any
   * other V4L2 control supported by the device.
   *
   * Typical use cases include:
   * - Adjusting image quality settings before capture
   * - Implementing manual controls in a camera app
   * - Responding to user input for camera tuning
   */
  class SetCameraControlUseCase {
    public:
      /**
       * @brief Constructs a SetCameraControlUseCase instance.
       *
       * @param repository Shared pointer to the camera repository implementation.
       *                   Must not be null.
       */
      explicit SetCameraControlUseCase(
        std::shared_ptr<Domain::Repositories::CameraRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the camera control setting.
       *
       * This method sends a control request to the specified camera device
       * to set the value of a given control ID.
       *
       * @param deviceNode The system file path to the camera device (e.g., "/dev/video0").
       * @param controlId  The V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
       * @param value      The integer value to set for the control.
       *
       * @return true if the control was successfully set, false otherwise.
       *
       * @throws CameraException if the device cannot be opened or the control
       *         operation fails due to device disconnection or system errors.
       */
      bool Execute(
        const std::string& deviceNode,
        uint32_t controlId,
        int32_t value
      ) {
        return repository_->SetControl(deviceNode, controlId, value);
      }

    private:
      std::shared_ptr<Domain::Repositories::CameraRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_CAMERA_CONTROL_USE_CASE_H_