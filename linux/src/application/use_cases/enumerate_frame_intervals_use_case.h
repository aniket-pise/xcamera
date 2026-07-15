// linux/src/application/use_cases/enumerate_frame_intervals_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_ENUMERATE_FRAME_INTERVALS_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_ENUMERATE_FRAME_INTERVALS_USE_CASE_H_

#include <linux/videodev2.h>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Application::UseCases {
	/**
	 * @brief Use case for enumerating supported frame intervals on a camera device.
	 *
	 * This use case queries the camera device for all supported frame intervals
	 * (frame rates) for a specific pixel format and frame size combination.
	 * The returned intervals may be discrete values, continuous ranges, or
	 * stepwise ranges depending on the device's capabilities.
	 *
	 * This class encapsulates the business logic for frame interval enumeration
	 * and delegates the actual device communication to the repository layer.
	 */
	class EnumerateFrameIntervalsUseCase {
		public:
		  /**
		   * @brief Constructs an EnumerateFrameIntervalsUseCase instance.
		   *
		   * @param repository Shared pointer to the camera repository implementation.
		   *                   Must not be null.
		   */
		  explicit EnumerateFrameIntervalsUseCase(
				std::shared_ptr<Domain::Repositories::CameraRepository> repository
			) : repository_(std::move(repository)) {}

		  /**
		   * @brief Executes the frame interval enumeration for a camera device.
		   *
		   * This method queries the camera device for all frame intervals supported
		   * by the specified pixel format and resolution combination.
		   *
		   * @param deviceNode The system file path to the camera device (e.g., "/dev/video0").
		   * @param pixelFormat The FourCC format specifier code.
		   * @param width The target frame width in pixels.
		   * @param height The target frame height in pixels.
		   *
		   * @return A vector of v4l2_frmivalenum structures describing the supported
		   *         frame intervals for the specified format and resolution.
		   *
		   * @throws CameraException if the device query fails or the device is
		   *         disconnected.
		   */
		  std::vector<v4l2_frmivalenum> Execute(
				const std::string& deviceNode,
		    uint32_t pixelFormat,
		    uint32_t width,
		    uint32_t height
		  ) {
		    return repository_->EnumerateFrameIntervals(
					deviceNode,
					pixelFormat,
					width,
					height
				);
		  }

		private:
			std::shared_ptr<Domain::Repositories::CameraRepository> repository_;
	};
}  // namespace XCamera::Application::UseCases

#endif  // XCAMERA_APPLICATION_USE_CASES_ENUMERATE_FRAME_INTERVALS_USE_CASE_H_