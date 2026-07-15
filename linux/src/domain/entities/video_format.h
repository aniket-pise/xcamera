// linux/src/domain/entities/video_format.h

#ifndef XCAMERA_DOMAIN_ENTITIES_VIDEO_FORMAT_H_
#define XCAMERA_DOMAIN_ENTITIES_VIDEO_FORMAT_H_

#include <cstdint>
#include <string>
#include <vector>

namespace XCamera::Domain::Entities {
  /**
   * @brief Represents a video format supported by a camera device.
   *
   * This structure holds all the parameters that define a specific
   * video format configuration, including the pixel format, frame
   * dimensions, and supported frame rates.
   *
   * Video formats are typically enumerated from the camera device
   * and represent the combinations of resolution and pixel format
   * that the hardware supports at various frame rates.
   */
  struct VideoFormat {
    /**
     * @brief The raw FourCC pixel format code.
     *
     * This integer value represents the FourCC (four-character code)
     * identifier for the pixel format, such as 'YUYV', 'NV12', or 'MJPG'.
     */
    uint32_t pixel_format;

    /**
     * @brief Human-readable name of the pixel format.
     *
     * This string provides a user-friendly display name for the pixel
     * format (e.g., "YUYV 4:2:2", "Motion-JPEG"), suitable for display
     * in user interfaces or logs.
     */
    std::string pixel_format_name;

    /**
     * @brief The width of the video frame in pixels.
     *
     * This value represents the horizontal resolution of the video capture.
     * Common values include 640, 1280, 1920, and 3840 for standard
     * resolutions like VGA, HD, Full HD, and 4K respectively.
     */
    uint32_t width;

    /**
     * @brief The height of the video frame in pixels.
     *
     * This value represents the vertical resolution of the video capture.
     * Common values include 480, 720, 1080, and 2160 for standard
     * resolutions like VGA, HD, Full HD, and 4K respectively.
     */
    uint32_t height;

    /**
     * @brief List of supported frame rates in frames per second.
     *
     * Each value in the list represents a frame rate that the camera device
     * supports for the given pixel format and resolution combination.
     * Frame rates are typically expressed as floating-point values
     * (e.g., 30.0, 60.0, 120.0) and may include fractional rates.
     */
    std::vector<double> fps_list;
  };
} // namespace XCamera::Domain::Entities

#endif // XCAMERA_DOMAIN_ENTITIES_VIDEO_FORMAT_H_