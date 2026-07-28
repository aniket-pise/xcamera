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
  int V4L2Driver::Open(const char* device_node) {
    return ::open(device_node, O_RDWR | O_NONBLOCK);
  }

  /**
   * @brief Closes a V4L2 device file descriptor.
   *
   * @param file_descriptor The file descriptor to close.
   * @return 0 on success, -1 on failure.
   */
  int V4L2Driver::Close(int file_descriptor) {
    return ::close(file_descriptor);
  }

  /**
   * @brief Queries the capabilities of a V4L2 device.
   *
   * @param file_descriptor The open file descriptor for the V4L2 device.
   * @param capability Pointer to a v4l2_capability structure to fill.
   * @return Status::Success on success, or an appropriate error status.
   */
  V4L2Driver::Status V4L2Driver::GetCapabilities(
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
  V4L2Driver::Status V4L2Driver::EnumerateFormats(
    const std::string& deviceNode,
    std::vector<V4L2FormatDescription>& formats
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
          V4L2FormatDescription format_desc;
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
          V4L2FormatDescription format_desc_min;
          format_desc_min.pixel_format = pixel_format;
          format_desc_min.pixel_format_name = name;
          format_desc_min.width = min_w;
          format_desc_min.height = min_h;
          format_desc_min.fps_list = {30.0};
          formats.push_back(format_desc_min);

          // Add the maximum size with default FPS.
          V4L2FormatDescription format_desc_max;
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
  V4L2Driver::Status V4L2Driver::EnumerateFrameSizes(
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
  V4L2Driver::Status V4L2Driver::EnumerateFrameIntervals(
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

  /**
   * @brief Gets the current value of a V4L2 control.
   *
   * This method retrieves the current value of the specified V4L2 control
   * from the device using the VIDIOC_G_CTRL ioctl.
   *
   * @param file_descriptor The open file descriptor for the V4L2 device.
   * @param control_id The V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
   * @param value Reference to an int32_t that will be set to the control's
   *              current value.
   *
   * @return Status::Success on success, Status::InvalidArguments if the
   *         file descriptor is invalid, or Status::EnumerationFailed
   *         if the control query fails.
   */
  V4L2Driver::Status V4L2Driver::GetControl(
    int file_descriptor,
    uint32_t control_id,
    int32_t& value
  ) {
    // Validate the file descriptor.
    if (file_descriptor < 0) {
      return Status::InvalidArguments;
    }

    // Prepare the control structure.
    struct v4l2_control ctrl;
    std::memset(&ctrl, 0, sizeof(ctrl));
    ctrl.id = control_id;

    // Get the control value using the VIDIOC_G_CTRL ioctl.
    if (ioctl(file_descriptor, VIDIOC_G_CTRL, &ctrl) < 0) {
      return Status::EnumerationFailed;
    }

    value = ctrl.value;
    return Status::Success;
  }

  /**
   * @brief Sets the value of a V4L2 control.
   *
   * This method sets the specified V4L2 control to the given value using
   * the VIDIOC_S_CTRL ioctl.
   *
   * @param file_descriptor The open file descriptor for the V4L2 device.
   * @param control_id The V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
   * @param value The value to set for the control.
   *
   * @return Status::Success on success, Status::InvalidArguments if the
   *         file descriptor is invalid, or Status::EnumerationFailed
   *         if the control set operation fails.
   */
  V4L2Driver::Status V4L2Driver::SetControl(
    int file_descriptor,
    uint32_t control_id,
    int32_t value
  ) {
    // Validate the file descriptor.
    if (file_descriptor < 0) {
      return Status::InvalidArguments;
    }

    // Prepare the control structure.
    struct v4l2_control ctrl;
    std::memset(&ctrl, 0, sizeof(ctrl));
    ctrl.id = control_id;
    ctrl.value = value;

    // Set the control value using the VIDIOC_S_CTRL ioctl.
    if (ioctl(file_descriptor, VIDIOC_S_CTRL, &ctrl) < 0) {
      return Status::EnumerationFailed;
    }

    return Status::Success;
  }

  /**
   * @brief Queries all supported controls for a V4L2 device.
   *
   * This method enumerates all V4L2 controls supported by the device,
   * including their IDs, names, types, value ranges, and current values.
   *
   * The method queries two control ranges:
   * - Standard V4L2 base controls (V4L2_CID_BASE to V4L2_CID_LASTP1)
   * - Extended camera class controls (V4L2_CID_CAMERA_CLASS_BASE)
   *
   * @param deviceNode The system file path to the V4L2 device.
   * @param controls Reference to a vector that will be populated with
   *                 V4L2ControlDescription objects for each supported control.
   *
   * @return Status::Success on successful enumeration,
   *         Status::DeviceOpenFailed if the device cannot be opened,
   *         or Status::EnumerationFailed if control enumeration fails.
   */
  V4L2Driver::Status V4L2Driver::QueryControls(
    const std::string& deviceNode,
    std::vector<V4L2ControlDescription>& controls
  ) {
    // Open the V4L2 device.
    int fd = Open(deviceNode.c_str());
    if (fd < 0) {
      return Status::DeviceOpenFailed;
    }

    struct v4l2_queryctrl queryctrl;
    std::memset(&queryctrl, 0, sizeof(queryctrl));

    // Enumerate standard V4L2 base control IDs.
    for (queryctrl.id = V4L2_CID_BASE; queryctrl.id < V4L2_CID_LASTP1; queryctrl.id++) {
      if (ioctl(fd, VIDIOC_QUERYCTRL, &queryctrl) == 0) {
        // Skip disabled controls.
        if (queryctrl.flags & V4L2_CTRL_FLAG_DISABLED) {
          continue;
        }

        // Build the control description.
        V4L2ControlDescription desc;
        desc.id = queryctrl.id;
        desc.name = reinterpret_cast<const char*>(queryctrl.name);
        desc.type = queryctrl.type;
        desc.minimum = queryctrl.minimum;
        desc.maximum = queryctrl.maximum;
        desc.step = queryctrl.step;
        desc.default_value = queryctrl.default_value;
        desc.flags = queryctrl.flags;

        // Retrieve the current value of the control.
        int32_t current_val = 0;
        if (GetControl(fd, queryctrl.id, current_val) == Status::Success) {
          desc.current_value = current_val;
        } else {
          desc.current_value = queryctrl.default_value;
        }

        controls.push_back(desc);
      }
    }

    // Enumerate extended camera class controls.
    for (queryctrl.id = V4L2_CID_CAMERA_CLASS_BASE;
         queryctrl.id < V4L2_CID_CAMERA_CLASS_BASE + 100;
         queryctrl.id++) {
      if (ioctl(fd, VIDIOC_QUERYCTRL, &queryctrl) == 0) {
        // Skip disabled controls.
        if (queryctrl.flags & V4L2_CTRL_FLAG_DISABLED) {
          continue;
        }

        // Build the control description.
        V4L2ControlDescription desc;
        desc.id = queryctrl.id;
        desc.name = reinterpret_cast<const char*>(queryctrl.name);
        desc.type = queryctrl.type;
        desc.minimum = queryctrl.minimum;
        desc.maximum = queryctrl.maximum;
        desc.step = queryctrl.step;
        desc.default_value = queryctrl.default_value;
        desc.flags = queryctrl.flags;

        // Retrieve the current value of the control.
        int32_t current_val = 0;
        if (GetControl(fd, queryctrl.id, current_val) == Status::Success) {
          desc.current_value = current_val;
        } else {
          desc.current_value = queryctrl.default_value;
        }

        controls.push_back(desc);
      }
    }

    Close(fd);
    return Status::Success;
  }
} // namespace XCamera::Data::Drivers::V4L2
