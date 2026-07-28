// linux/src/data/drivers/v4l2/virtual_camera_sink.cc

#include <cstring>
#include <fcntl.h>
#include <linux/videodev2.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include "virtual_camera_sink.h"

namespace XCamera::Data::Drivers::V4L2 {
  /**
   * @brief Constructs a VirtualCameraSink instance.
   *
   * Initializes the virtual camera sink with default state.
   * The device is not opened until Open() is called.
   */
  VirtualCameraSink::VirtualCameraSink() = default;

  /**
   * @brief Destructor.
   *
   * Automatically closes the virtual camera device if it is currently open.
   */
  VirtualCameraSink::~VirtualCameraSink() {
    Close();
  }

  /**
   * @brief Opens the target v4l2loopback device node and configures output format.
   *
   * This method opens the specified virtual camera device and configures
   * the video format with the given dimensions.
   *
   * @param device_node The system file path to the v4l2loopback device.
   * @param width The frame width in pixels.
   * @param height The frame height in pixels.
   *
   * @return true if the device was successfully opened and configured,
   *         false otherwise.
   */
  bool VirtualCameraSink::Open(const std::string& device_node, uint32_t width, uint32_t height) {
    // Close any existing open device.
    Close();

    // Open the virtual camera device in read-write mode.
    fd_ = ::open(device_node.c_str(), O_RDWR);
    if (fd_ < 0) {
      return false;
    }

    // Configure the video output format.
    struct v4l2_format fmt{};
    fmt.type = V4L2_BUF_TYPE_VIDEO_OUTPUT;
    fmt.fmt.pix.width = width;
    fmt.fmt.pix.height = height;
    fmt.fmt.pix.pixelformat = V4L2_PIX_FMT_ABGR32;  // Use ABGR32 format.
    fmt.fmt.pix.sizeimage = width * height * 4;     // 4 bytes per pixel.
    fmt.fmt.pix.field = V4L2_FIELD_NONE;            // Progressive video.

    // Apply the format using the VIDIOC_S_FMT ioctl.
    if (::ioctl(fd_, VIDIOC_S_FMT, &fmt) < 0) {
      ::close(fd_);
      fd_ = -1;
      return false;
    }

    // Store the device information.
    device_node_ = device_node;
    width_ = width;
    height_ = height;
    return true;
  }

  /**
   * @brief Writes an ABGR video frame to the virtual camera stream.
   *
   * This method sends a video frame to the virtual camera device, making
   * it available to applications consuming the virtual camera stream.
   *
   * @param abgr_data Pointer to the ABGR pixel data.
   * @param width The frame width in pixels.
   * @param height The frame height in pixels.
   *
   * @return true if the frame was successfully written, false otherwise.
   */
  bool VirtualCameraSink::WriteFrame(const uint8_t* abgr_data, uint32_t width, uint32_t height) {
    // Validate that the device is open and data is valid.
    if (fd_ < 0 || !abgr_data) return false;

    // Calculate the total frame size in bytes.
    size_t size = width * height * 4;

    // Write the frame data to the virtual camera device.
    ssize_t ret = ::write(fd_, abgr_data, size);

    // Return true if all bytes were written successfully.
    return ret == static_cast<ssize_t>(size);
  }

  /**
   * @brief Closes the virtual camera node.
   *
   * This method closes the virtual camera device and releases associated
   * resources. The device can be reopened with Open().
   */
  void VirtualCameraSink::Close() {
    if (fd_ >= 0) {
      ::close(fd_);
      fd_ = -1;
    }
  }
} // namespace XCamera::Data::Drivers::V4L2
