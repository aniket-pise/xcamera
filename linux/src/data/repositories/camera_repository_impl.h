// linux/src/data/repositories/camera_repository_impl.h

#ifndef XCAMERA_DATA_REPOSITORIES_CAMERA_REPOSITORY_IMPL_H_
#define XCAMERA_DATA_REPOSITORIES_CAMERA_REPOSITORY_IMPL_H_

#include "../../../src/domain/repositories/camera_repository.h"

namespace XCamera::Data::Repositories {
	/**
	 * @brief Concrete implementation of the CameraRepository interface.
	 *
	 * This class implements the domain repository interface by coordinating
	 * data operations between the domain layer and the underlying platform
	 * drivers (udev and V4L2).
	 *
	 * The implementation handles device discovery through udev and capability
	 * enumeration through V4L2 system calls, translating raw platform data
	 * into domain entities.
	 */
	class CameraRepositoryImpl : public Domain::Repositories::CameraRepository {
		public:
		  /**
		   * @brief Default constructor.
		   */
		  CameraRepositoryImpl() = default;

		  /**
		   * @brief Default destructor.
		   */
		  ~CameraRepositoryImpl() override = default;

		  /**
		   * @brief Retrieves all available camera devices connected to the system.
		   *
		   * This method uses udev to discover and enumerate all video capture
		   * devices in the "video4linux" subsystem.
		   *
		   * @return A vector of CameraDescription objects for each detected camera.
		   *
		   * @throws CameraEnumerationException if device enumeration fails.
		   */
		  std::vector<Domain::Entities::CameraDescription> GetAvailableCameras() override;

		  /**
		   * @brief Retrieves all supported video formats for a specific camera device.
		   *
		   * This method uses V4L2 system calls to query all supported formats,
		   * resolutions, and frame rates for the specified device node.
		   *
		   * @param deviceNode The system file path to the camera device
		   *                   (e.g., "/dev/video0").
		   *
		   * @return A vector of VideoFormat objects for the supported formats.
		   *
		   * @throws CameraEnumerationException if the format query fails.
		   */
		  std::vector<Domain::Entities::VideoFormat> GetSupportedFormats(const std::string& deviceNode) override;

		  /**
		   * @brief Enumerates all supported frame sizes for a specific format.
		   *
		   * This method uses V4L2 VIDIOC_ENUM_FRAMESIZES ioctl to query all
		   * supported frame sizes for the specified pixel format.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @param pixelFormat The FourCC format specifier code.
		   *
		   * @return A vector of v4l2_frmsizeenum structures for each supported size.
		   *
		   * @throws CameraEnumerationException if the size enumeration fails.
		   */
		  std::vector<v4l2_frmsizeenum> EnumerateFrameSizes(
		  	const std::string& deviceNode,
				uint32_t pixelFormat
			) override;

		  /**
		   * @brief Enumerates all supported frame intervals for a specific format
		   *        and resolution.
		   *
		   * This method uses V4L2 VIDIOC_ENUM_FRAMEINTERVALS ioctl to query all
		   * supported frame intervals for the specified format and resolution.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @param pixelFormat The FourCC format specifier code.
		   * @param width The frame width in pixels.
		   * @param height The frame height in pixels.
		   *
		   * @return A vector of v4l2_frmivalenum structures for each supported interval.
		   *
		   * @throws CameraEnumerationException if the interval enumeration fails.
		   */
		  std::vector<v4l2_frmivalenum> EnumerateFrameIntervals(
		  	const std::string& deviceNode,
		  	uint32_t pixelFormat,
		  	uint32_t width,
		  	uint32_t height
		  ) override;

		  /**
		   * @brief Queries the current value of a V4L2 device control.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @param controlId The V4L2 control identifier ID (e.g. V4L2_CID_BRIGHTNESS).
		   * @param value Reference to integer where the retrieved control value will be stored.
		   * @return True if query succeeded, false otherwise.
		   */
		  bool GetControl(const std::string& deviceNode, uint32_t controlId, int32_t& value) override;

		  /**
		   * @brief Sets the value of a V4L2 device control.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @param controlId The V4L2 control identifier ID.
		   * @param value The value to apply to the control.
		   * @return True if update succeeded, false otherwise.
		   */
		  bool SetControl(const std::string& deviceNode, uint32_t controlId, int32_t value) override;

		  /**
		   * @brief Enumerates all queryable user/camera controls supported by the device.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @return A vector of V4L2Control domain entities matching all supported controls.
		   */
		  std::vector<Domain::Entities::V4L2Control> QueryControls(const std::string& deviceNode) override;
	};
} // namespace XCamera::Data::Repositories

#endif // XCAMERA_DATA_REPOSITORIES_CAMERA_REPOSITORY_IMPL_H_