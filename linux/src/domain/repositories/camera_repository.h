// linux/src/domain/repositories/camera_repository.h

#ifndef XCAMERA_DOMAIN_REPOSITORIES_CAMERA_REPOSITORY_H_
#define XCAMERA_DOMAIN_REPOSITORIES_CAMERA_REPOSITORY_H_

#include <linux/videodev2.h>
#include <string>
#include <vector>

#include "../../domain/entities/camera_description.h"
#include "../../domain/entities/video_format.h"

namespace XCamera::Domain::Repositories {
	/**
	 * @brief Repository interface for camera device discovery and capability
	 *        enumeration.
	 *
	 * This interface defines the contract for camera device management operations
	 * in the domain layer. It abstracts the underlying platform-specific
	 * implementations for device discovery, format enumeration, and capability
	 * queries.
	 *
	 * Implementations of this interface are responsible for translating
	 * platform-specific device operations into domain-level abstractions.
	 */
	class CameraRepository {
		public:
		  virtual ~CameraRepository() = default;

		  /**
		   * @brief Retrieves all available camera devices connected to the system.
		   *
		   * This method discovers and enumerates all video capture devices
		   * (e.g., webcams, capture cards) connected to the system.
		   *
		   * @return A vector of CameraDescription objects containing detailed
		   *         information about each detected camera.
		   *
		   * @throws CameraException if device enumeration fails due to
		   *         permission issues, driver problems, or other system-level errors.
		   */
		  virtual std::vector<Entities::CameraDescription> GetAvailableCameras() = 0;

		  /**
		   * @brief Retrieves all supported video formats for a specific camera device.
		   *
		   * This method queries the camera device for all supported video formats,
		   * including pixel formats, resolutions, and frame rates.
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
		  virtual std::vector<Entities::VideoFormat> GetSupportedFormats(const std::string& deviceNode) = 0;

		  /**
		   * @brief Enumerates all supported frame sizes for a specific format.
		   *
		   * This method queries the device for all supported frame sizes for the
		   * specified pixel format. The returned sizes may be discrete values,
		   * continuous ranges, or stepwise ranges depending on the device's
		   * capabilities.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @param pixelFormat The FourCC format specifier code.
		   *
		   * @return A vector of v4l2_frmsizeenum structures describing the
		   *         supported frame sizes for the specified format.
		   *
		   * @throws CameraException if the size enumeration fails.
		   */
		  virtual std::vector<v4l2_frmsizeenum> EnumerateFrameSizes(
				const std::string& deviceNode,
				uint32_t pixelFormat
			) = 0;

		  /**
		   * @brief Enumerates all supported frame intervals for a specific format
		   *        and resolution.
		   *
		   * This method queries the device for all supported frame intervals
		   * (frame rates) for the specified pixel format and frame size combination.
		   * The returned intervals may be discrete values, continuous ranges, or
		   * stepwise ranges.
		   *
		   * @param deviceNode The system file path to the camera device.
		   * @param pixelFormat The FourCC format specifier code.
		   * @param width The frame width in pixels.
		   * @param height The frame height in pixels.
		   *
		   * @return A vector of v4l2_frmivalenum structures describing the
		   *         supported timing capabilities for the specified resolution
		   *         and format.
		   *
		   * @throws CameraException if the interval enumeration fails.
		   */
		  virtual std::vector<v4l2_frmivalenum> EnumerateFrameIntervals(
				const std::string& deviceNode,
		    uint32_t pixelFormat,
		    uint32_t width,
				uint32_t height
		  ) = 0;
	};
} // namespace XCamera::Domain::Repositories

#endif // XCAMERA_DOMAIN_REPOSITORIES_CAMERA_REPOSITORY_H_