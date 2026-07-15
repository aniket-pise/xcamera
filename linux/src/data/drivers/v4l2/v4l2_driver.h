// linux/src/data/drivers/v4l2/v4l2_driver.h

#ifndef XCAMERA_DATA_DRIVERS_V4L2_V4L2_DRIVER_H_
#define XCAMERA_DATA_DRIVERS_V4L2_V4L2_DRIVER_H_

#include <cstdint>
#include <linux/videodev2.h>
#include <string>
#include <vector>

namespace XCamera::Data::Drivers::V4L2 {
  /**
   * @brief Represents a V4L2 video format description.
   *
   * This structure holds comprehensive information about a video format
   * supported by a V4L2 device, including the pixel format, resolution,
   * and supported frame rates.
   */
  struct V4l2FormatDescription {
    /**
     * @brief The FourCC pixel format code.
     *
     * This is the raw FourCC code (e.g., 'YUYV', 'NV12', 'MJPG') that
     * identifies the pixel format used by the device.
     */
    uint32_t pixel_format;

    /**
     * @brief Human-readable name of the pixel format.
     *
     * This provides a descriptive name for the format (e.g., "YUYV 4:2:2",
     * "Motion-JPEG") suitable for display in user interfaces.
     */
    std::string pixel_format_name;

    /**
     * @brief Frame width in pixels.
     */
    uint32_t width;

    /**
     * @brief Frame height in pixels.
     */
    uint32_t height;

    /**
     * @brief List of supported frame rates in frames per second.
     *
     * This contains all frame rates (e.g., 30.0, 60.0, 120.0) that the
     * device supports for this format and resolution combination.
     */
    std::vector<double> fps_list;
  };

  /**
   * @brief Driver class for interacting with V4L2 (Video4Linux2) devices.
   *
   * This class provides low-level operations for V4L2 device management,
   * including device opening/closing, capability queries, format enumeration,
   * frame size enumeration, and frame interval enumeration.
   *
   * All methods are static to provide a stateless interface to the V4L2
   * subsystem, with file descriptors passed between operations as needed.
   */
  class V4l2Driver {
    public:
      /**
       * @brief Status codes returned by V4L2 driver operations.
       */
      enum class Status {
        Success = 0,               ///< Operation completed successfully.
        InvalidArguments = 1,      ///< Invalid arguments provided to the function.
        DeviceOpenFailed = 2,      ///< Failed to open the V4L2 device.
        QueryCapabilityFailed = 3, ///< Failed to query device capabilities.
        EnumerationFailed = 4,     ///< Failed to enumerate device properties.
      };

      /**
       * @brief Opens a V4L2 device node.
       *
       * @param device_node The system file path to the V4L2 device
       *                    (e.g., "/dev/video0").
       *
       * @return A file descriptor on success, -1 on failure.
       */
      static int Open(const char* device_node);

      /**
       * @brief Closes a V4L2 device file descriptor.
       *
       * @param file_descriptor The file descriptor to close.
       *
       * @return 0 on success, -1 on failure.
       */
      static int Close(int file_descriptor);

      /**
       * @brief Queries the capabilities of a V4L2 device.
       *
       * @param file_descriptor The open file descriptor for the V4L2 device.
       * @param capability Pointer to a v4l2_capability structure that will be
       *                   filled with the device capabilities.
       *
       * @return Status::Success on success, or an appropriate error status
       *         if the query fails.
       */
      static Status GetCapabilities(
        int file_descriptor,
        v4l2_capability* capability
      );

      /**
       * @brief Enumerates all supported video formats for a V4L2 device.
       *
       * @param deviceNode The system file path to the V4L2 device
       *                   (e.g., "/dev/video0").
       * @param formats Reference to a vector that will be populated with
       *                V4l2FormatDescription objects for each supported format.
       *
       * @return Status::Success on successful enumeration,
       *         Status::DeviceOpenFailed if the device cannot be opened,
       *         or Status::EnumerationFailed if format enumeration fails.
       */
      static Status EnumerateFormats(
        const std::string& deviceNode,
        std::vector<V4l2FormatDescription>& formats
      );

      /**
       * @brief Enumerates all supported frame sizes for a specific format.
       *
       * @param deviceNode The system file path to the V4L2 device.
       * @param pixelFormat The FourCC pixel format code to query.
       * @param sizes Reference to a vector that will be populated with
       *              v4l2_frmsizeenum structures for each supported size.
       *
       * @return Status::Success on successful enumeration,
       *         Status::DeviceOpenFailed if the device cannot be opened,
       *         or Status::EnumerationFailed if size enumeration fails.
       */
      static Status EnumerateFrameSizes(
        const std::string& deviceNode,
        uint32_t pixelFormat,
        std::vector<v4l2_frmsizeenum>& sizes
      );

      /**
       * @brief Enumerates all supported frame intervals for a specific format
       *        and resolution.
       *
       * @param deviceNode The system file path to the V4L2 device.
       * @param pixelFormat The FourCC pixel format code to query.
       * @param width The frame width in pixels.
       * @param height The frame height in pixels.
       * @param intervals Reference to a vector that will be populated with
       *                  v4l2_frmivalenum structures for each supported interval.
       *
       * @return Status::Success on successful enumeration,
       *         Status::DeviceOpenFailed if the device cannot be opened,
       *         or Status::EnumerationFailed if interval enumeration fails.
       */
      static Status EnumerateFrameIntervals(
        const std::string& deviceNode,
        uint32_t pixelFormat,
        uint32_t width,
        uint32_t height,
        std::vector<v4l2_frmivalenum>& intervals
      );
  };
} // namespace XCamera::Data::Drivers::V4L2

#endif // XCAMERA_DATA_DRIVERS_V4L2_V4L2_DRIVER_H_