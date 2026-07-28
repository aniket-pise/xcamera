// linux/src/data/repositories/camera_repository_impl.cc

#include <cstdio>

#include "../../../src/data/drivers/udev/udev_driver.h"
#include "../../../src/data/drivers/v4l2/v4l2_driver.h"

#include "camera_repository_impl.h"

namespace XCamera::Data::Repositories {
  /**
   * @brief Retrieves all available camera devices connected to the system.
   *
   * This method uses udev to discover video devices and V4L2 to query
   * their capabilities, building a complete description for each camera.
   *
   * @return A vector of CameraDescription objects for each detected camera.
   */
  std::vector<Domain::Entities::CameraDescription> CameraRepositoryImpl::GetAvailableCameras() {
    std::vector<Domain::Entities::CameraDescription> result;

    // Step 1: Enumerate all V4L2 devices using udev.
    std::vector<Drivers::Udev::UdevCameraDevice> udev_devices;
    if (Drivers::Udev::UdevDriver::EnumerateDevices(udev_devices) !=
        Drivers::Udev::UdevDriver::Status::Success) {
      return result;
    }

    // Step 2: Query each device's capabilities using V4L2.
    for (const auto& dev : udev_devices) {
      // Open the V4L2 device.
      int fd = Drivers::V4L2::V4L2Driver::Open(dev.node.c_str());
      if (fd < 0) {
        continue;
      }

      // Query device capabilities.
      v4l2_capability cap;
      Drivers::V4L2::V4L2Driver::Status cap_status =
          Drivers::V4L2::V4L2Driver::GetCapabilities(fd, &cap);
      Drivers::V4L2::V4L2Driver::Close(fd);

      if (cap_status != Drivers::V4L2::V4L2Driver::Status::Success) {
        continue;
      }

      // Determine the effective capabilities (consider device caps).
      uint32_t caps = cap.capabilities;
      if (caps & V4L2_CAP_DEVICE_CAPS) {
        caps = cap.device_caps;
      }

      // Skip devices that don't support video capture.
      if (!(caps & (V4L2_CAP_VIDEO_CAPTURE | V4L2_CAP_VIDEO_CAPTURE_MPLANE))) {
        continue;
      }

      // Build the camera description entity.
      Domain::Entities::CameraDescription desc;
      desc.index = dev.index;
      desc.node = dev.node;
      desc.name = reinterpret_cast<char*>(cap.card);
      desc.driver = reinterpret_cast<char*>(cap.driver);
      desc.bus_info = reinterpret_cast<char*>(cap.bus_info);

      // Format the driver version as a semver string.
      char version_buf[64];
      std::snprintf(
        version_buf,
        sizeof(version_buf),
        "%d.%d.%d",
        (cap.version >> 16) & 0xFF,
        (cap.version >> 8) & 0xFF,
        cap.version & 0xFF
      );
      desc.driver_version = version_buf;
      desc.driver_capabilities = cap.capabilities;
      desc.device_capabilities = cap.device_caps;

      result.push_back(desc);
    }

    return result;
  }

  /**
   * @brief Retrieves all supported video formats for a specific camera device.
   *
   * This method uses V4L2 to enumerate all supported formats, resolutions,
   * and frame rates for the specified device node.
   *
   * @param deviceNode The system file path to the camera device.
   * @return A vector of VideoFormat objects for the supported formats.
   */
  std::vector<Domain::Entities::VideoFormat> CameraRepositoryImpl::GetSupportedFormats(const std::string& deviceNode) {
    std::vector<Domain::Entities::VideoFormat> result;

    // Enumerate all formats using the V4L2 driver.
    std::vector<Drivers::V4L2::V4L2FormatDescription> v4l2_formats;
    if (Drivers::V4L2::V4L2Driver::EnumerateFormats(deviceNode, v4l2_formats) !=
        Drivers::V4L2::V4L2Driver::Status::Success) {
      return result;
    }

    // Convert V4L2 format descriptions to domain entities.
    for (const auto& fmt : v4l2_formats) {
      Domain::Entities::VideoFormat video_fmt;
      video_fmt.pixel_format = fmt.pixel_format;
      video_fmt.pixel_format_name = fmt.pixel_format_name;
      video_fmt.width = fmt.width;
      video_fmt.height = fmt.height;
      video_fmt.fps_list = fmt.fps_list;
      result.push_back(video_fmt);
    }

    return result;
  }

  /**
   * @brief Enumerates all supported frame sizes for a specific format.
   *
   * This method uses V4L2 to query all supported frame sizes for the
   * specified pixel format.
   *
   * @param deviceNode The system file path to the camera device.
   * @param pixelFormat The FourCC format specifier code.
   * @return A vector of v4l2_frmsizeenum structures for each supported size.
   */
  std::vector<v4l2_frmsizeenum> CameraRepositoryImpl::EnumerateFrameSizes(
    const std::string& deviceNode,
    uint32_t pixelFormat
  ) {
    std::vector<v4l2_frmsizeenum> sizes;

    // Delegate to the V4L2 driver for size enumeration.
    Drivers::V4L2::V4L2Driver::EnumerateFrameSizes(
      deviceNode,
      pixelFormat,
      sizes
    );
    return sizes;
  }

  /**
   * @brief Enumerates all supported frame intervals for a specific format
   *        and resolution.
   *
   * This method uses V4L2 to query all supported frame intervals for the
   * specified format and resolution.
   *
   * @param deviceNode The system file path to the camera device.
   * @param pixelFormat The FourCC format specifier code.
   * @param width The frame width in pixels.
   * @param height The frame height in pixels.
   * @return A vector of v4l2_frmivalenum structures for each supported interval.
   */
  std::vector<v4l2_frmivalenum> CameraRepositoryImpl::EnumerateFrameIntervals(
    const std::string& deviceNode,
    uint32_t pixelFormat,
    uint32_t width,
    uint32_t height
  ) {
    std::vector<v4l2_frmivalenum> intervals;

    // Delegate to the V4L2 driver for interval enumeration.
    Drivers::V4L2::V4L2Driver::EnumerateFrameIntervals(
      deviceNode,
      pixelFormat,
      width,
      height,
      intervals
    );

    return intervals;
  }

  /**
   * @brief Queries the current value of a V4L2 device control.
   *
   * @param deviceNode The system file path to the camera device.
   * @param controlId The V4L2 control identifier ID.
   * @param value Reference to integer where the retrieved control value will be stored.
   * @return True if query succeeded, false otherwise.
   */
  bool CameraRepositoryImpl::GetControl(const std::string& deviceNode, uint32_t controlId, int32_t& value) {
    int fd = Drivers::V4L2::V4L2Driver::Open(deviceNode.c_str());
    if (fd < 0) return false;
    auto status = Drivers::V4L2::V4L2Driver::GetControl(fd, controlId, value);
    Drivers::V4L2::V4L2Driver::Close(fd);
    return status == Drivers::V4L2::V4L2Driver::Status::Success;
  }

  /**
   * @brief Sets the value of a V4L2 device control.
   *
   * @param deviceNode The system file path to the camera device.
   * @param controlId The V4L2 control identifier ID.
   * @param value The value to apply to the control.
   * @return True if update succeeded, false otherwise.
   */
  bool CameraRepositoryImpl::SetControl(const std::string& deviceNode, uint32_t controlId, int32_t value) {
    int fd = Drivers::V4L2::V4L2Driver::Open(deviceNode.c_str());
    if (fd < 0) return false;
    auto status = Drivers::V4L2::V4L2Driver::SetControl(fd, controlId, value);
    Drivers::V4L2::V4L2Driver::Close(fd);
    return status == Drivers::V4L2::V4L2Driver::Status::Success;
  }

  /**
   * @brief Enumerates all queryable user/camera controls supported by the device.
   *
   * @param deviceNode The system file path to the camera device.
   * @return A vector of V4L2Control domain entities matching all supported controls.
   */
  std::vector<Domain::Entities::V4L2Control> CameraRepositoryImpl::QueryControls(const std::string& deviceNode) {
    std::vector<Drivers::V4L2::V4L2ControlDescription> driver_controls;
    Drivers::V4L2::V4L2Driver::QueryControls(deviceNode, driver_controls);

    std::vector<Domain::Entities::V4L2Control> result;
    for (const auto& ctrl : driver_controls) {
      Domain::Entities::V4L2Control c;
      c.id = ctrl.id;
      c.name = ctrl.name;
      c.type = ctrl.type;
      c.minimum = ctrl.minimum;
      c.maximum = ctrl.maximum;
      c.step = ctrl.step;
      c.default_value = ctrl.default_value;
      c.current_value = ctrl.current_value;
      c.flags = ctrl.flags;
      result.push_back(c);
    }
    return result;
  }
} // namespace XCamera::Data::Repositories
