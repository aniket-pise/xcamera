// linux/src/data/drivers/v4l2/v4l2_driver.cc

#include <cstring>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include "v4l2_driver.h"

namespace XCamera::Data::Drivers::V4L2 {
  /**
   * @brief Opens a V4L2 device node for reading and writing.
   *
   * @param device_node The system file path to the V4L2 device.
   * @return A file descriptor on success, -1 on failure.
   */
  int V4l2Driver::Open(const char* device_node) {
    return ::open(device_node, O_RDWR | O_NONBLOCK);
  }

  /**
   * @brief Closes a V4L2 device file descriptor.
   *
   * @param file_descriptor The file descriptor to close.
   * @return 0 on success, -1 on failure.
   */
  int V4l2Driver::Close(int file_descriptor) {
    return ::close(file_descriptor);
  }

  /**
   * @brief Queries the capabilities of a V4L2 device.
   *
   * @param file_descriptor The open file descriptor for the V4L2 device.
   * @param capability Pointer to a v4l2_capability structure to fill.
   * @return Status::Success on success, or an appropriate error status.
   */
  V4l2Driver::Status V4l2Driver::GetCapabilities(
    int file_descriptor,
    v4l2_capability* capability
  ) {
    // Validate input parameters.
    if (file_descriptor < 0 || capability == nullptr) {
      return Status::InvalidArguments;
    }

    // Clear the capability structure before querying.
    std::memset(capability, 0, sizeof(v4l2_capability));

    // Query device capabilities using the VIDIOC_QUERYCAP ioctl.
    if (ioctl(file_descriptor, VIDIOC_QUERYCAP, capability) < 0) {
      return Status::QueryCapabilityFailed;
    }

    return Status::Success;
  }

  /**
   * @brief Enumerates all supported video formats for a V4L2 device.
   *
   * This method performs a comprehensive enumeration of all formats,
   * resolutions, and frame rates supported by the device.
   *
   * @param deviceNode The system file path to the V4L2 device.
   * @param formats Reference to a vector to populate with format descriptions.
   * @return Status::Success on success, or an appropriate error status.
   */
  V4l2Driver::Status V4l2Driver::EnumerateFormats(
    const std::string& deviceNode,
    std::vector<V4l2FormatDescription>& formats
  ) {
    // Open the V4L2 device.
    int fd = Open(deviceNode.c_str());
    if (fd < 0) {
      return Status::DeviceOpenFailed;
    }

    // Query device capabilities to determine buffer type.
    v4l2_capability cap;
    if (GetCapabilities(fd, &cap) != Status::Success) {
      Close(fd);
      return Status::EnumerationFailed;
    }

    // Determine the correct buffer type based on device capabilities.
    uint32_t caps = cap.capabilities;
    if (caps & V4L2_CAP_DEVICE_CAPS) {
      caps = cap.device_caps;
    }

    uint32_t buf_type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
    if (caps & V4L2_CAP_VIDEO_CAPTURE_MPLANE) {
      buf_type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
    } else if (caps & V4L2_CAP_VIDEO_CAPTURE) {
      buf_type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
    } else {
      Close(fd);
      return Status::EnumerationFailed;
    }

    // Enumerate all supported video formats.
    v4l2_fmtdesc fmtdesc{};
    fmtdesc.type = buf_type;
    fmtdesc.index = 0;

    while (ioctl(fd, VIDIOC_ENUM_FMT, &fmtdesc) >= 0) {
      uint32_t pixel_format = fmtdesc.pixelformat;
      std::string name(reinterpret_cast<char*>(fmtdesc.description));

      // Enumerate frame sizes for this format.
      v4l2_frmsizeenum frmsize{};
      frmsize.pixel_format = pixel_format;
      frmsize.index = 0;

      while (ioctl(fd, VIDIOC_ENUM_FRAMESIZES, &frmsize) >= 0) {
        if (frmsize.type == V4L2_FRMSIZE_TYPE_DISCRETE) {
          // Handle discrete frame sizes.
          uint32_t width = frmsize.discrete.width;
          uint32_t height = frmsize.discrete.height;

          // Enumerate frame intervals for this resolution.
          v4l2_frmivalenum frmival{};
          frmival.pixel_format = pixel_format;
          frmival.width = width;
          frmival.height = height;
          frmival.index = 0;

          std::vector<double> fps_list;
          while (ioctl(fd, VIDIOC_ENUM_FRAMEINTERVALS, &frmival) >= 0) {
            if (frmival.type == V4L2_FRMIVAL_TYPE_DISCRETE) {
              // Calculate FPS from discrete interval.
              if (frmival.discrete.numerator > 0) {
                double fps = static_cast<double>(frmival.discrete.denominator) / static_cast<double>(frmival.discrete.numerator);
                fps_list.push_back(fps);
              }
            } else {
              // Handle stepwise intervals by capturing min and max FPS.
              if (frmival.stepwise.min.numerator > 0) {
                double min_fps = static_cast<double>(frmival.stepwise.min.denominator) / static_cast<double>(frmival.stepwise.min.numerator);
                fps_list.push_back(min_fps);
              }
              if (frmival.stepwise.max.numerator > 0) {
                double max_fps = static_cast<double>(frmival.stepwise.max.denominator) / static_cast<double>(frmival.stepwise.max.numerator);
                fps_list.push_back(max_fps);
              }
              break;
            }

            frmival.index++;
          }

          // Create and store the format description.
          V4l2FormatDescription format_desc;
          format_desc.pixel_format = pixel_format;
          format_desc.pixel_format_name = name;
          format_desc.width = width;
          format_desc.height = height;
          format_desc.fps_list = fps_list;
          formats.push_back(format_desc);
        } else {
          // Handle stepwise frame sizes by capturing min and max.
          uint32_t min_w = frmsize.stepwise.min_width;
          uint32_t max_w = frmsize.stepwise.max_width;
          uint32_t min_h = frmsize.stepwise.min_height;
          uint32_t max_h = frmsize.stepwise.max_height;

          // Add the minimum size with default FPS.
          V4l2FormatDescription format_desc_min;
          format_desc_min.pixel_format = pixel_format;
          format_desc_min.pixel_format_name = name;
          format_desc_min.width = min_w;
          format_desc_min.height = min_h;
          format_desc_min.fps_list = {30.0};
          formats.push_back(format_desc_min);

          // Add the maximum size with default FPS.
          V4l2FormatDescription format_desc_max;
          format_desc_max.pixel_format = pixel_format;
          format_desc_max.pixel_format_name = name;
          format_desc_max.width = max_w;
          format_desc_max.height = max_h;
          format_desc_max.fps_list = {30.0};
          formats.push_back(format_desc_max);
          break;
        }

        frmsize.index++;
      }

      fmtdesc.index++;
    }

    Close(fd);
    return Status::Success;
  }

  /**
   * @brief Enumerates all supported frame sizes for a specific format.
   *
   * @param deviceNode The system file path to the V4L2 device.
   * @param pixelFormat The FourCC pixel format code to query.
   * @param sizes Reference to a vector to populate with frame size entries.
   * @return Status::Success on success, or an appropriate error status.
   */
  V4l2Driver::Status V4l2Driver::EnumerateFrameSizes(
    const std::string& deviceNode,
    uint32_t pixelFormat,
    std::vector<v4l2_frmsizeenum>& sizes
  ) {
    // Open the V4L2 device.
    int fd = Open(deviceNode.c_str());
    if (fd < 0) {
      return Status::DeviceOpenFailed;
    }

    // Enumerate frame sizes using the VIDIOC_ENUM_FRAMESIZES ioctl.
    v4l2_frmsizeenum frmsize{};
    frmsize.pixel_format = pixelFormat;
    frmsize.index = 0;

    while (ioctl(fd, VIDIOC_ENUM_FRAMESIZES, &frmsize) >= 0) {
      sizes.push_back(frmsize);
      frmsize.index++;
    }

    Close(fd);
    return Status::Success;
  }

  /**
   * @brief Enumerates all supported frame intervals for a specific format
   *        and resolution.
   *
   * @param deviceNode The system file path to the V4L2 device.
   * @param pixelFormat The FourCC pixel format code to query.
   * @param width The frame width in pixels.
   * @param height The frame height in pixels.
   * @param intervals Reference to a vector to populate with frame interval entries.
   * @return Status::Success on success, or an appropriate error status.
   */
  V4l2Driver::Status V4l2Driver::EnumerateFrameIntervals(
    const std::string& deviceNode,
    uint32_t pixelFormat,
    uint32_t width,
    uint32_t height,
    std::vector<v4l2_frmivalenum>& intervals
  ) {
    // Open the V4L2 device.
    int fd = Open(deviceNode.c_str());
    if (fd < 0) {
      return Status::DeviceOpenFailed;
    }

    // Enumerate frame intervals using the VIDIOC_ENUM_FRAMEINTERVALS ioctl.
    v4l2_frmivalenum frmival{};
    frmival.pixel_format = pixelFormat;
    frmival.width = width;
    frmival.height = height;
    frmival.index = 0;

    while (ioctl(fd, VIDIOC_ENUM_FRAMEINTERVALS, &frmival) >= 0) {
      intervals.push_back(frmival);
      frmival.index++;
    }

    Close(fd);
    return Status::Success;
  }
} // namespace XCamera::Data::Drivers::V4L2