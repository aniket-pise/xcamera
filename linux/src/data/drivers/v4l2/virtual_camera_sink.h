// linux/src/data/drivers/v4l2/virtual_camera_sink.h

#ifndef XCAMERA_DATA_DRIVERS_V4L2_VIRTUAL_CAMERA_SINK_H_
#define XCAMERA_DATA_DRIVERS_V4L2_VIRTUAL_CAMERA_SINK_H_

#include <cstdint>
#include <string>

namespace XCamera::Data::Drivers::V4L2 {
  /**
   * @brief Writes video frames to v4l2loopback virtual camera nodes (/dev/videoX).
   *
   * This class provides a sink interface for sending video frames to a
   * v4l2loopback virtual camera device. This enables applications to
   * present processed or generated video streams as virtual camera devices
   * that can be used by other applications.
   *
   * v4l2loopback is a Linux kernel module that creates virtual video devices.
   * It allows:
   * - Creating virtual cameras that appear as real /dev/videoX devices
   * - Streaming video data from applications to other applications
   * - Testing and development without physical cameras
   * - Screen sharing and virtual webcam functionality
   *
   * Typical use cases:
   * - Broadcasting application output as a virtual webcam
   * - Testing camera applications without physical hardware
   * - Implementing virtual background or effects pipelines
   * - Screen capture streaming to video conferencing apps
   */
  class VirtualCameraSink {
    public:
      /**
       * @brief Constructs a VirtualCameraSink instance.
       */
      VirtualCameraSink();

      /**
       * @brief Destructor.
       *
       * Automatically closes the virtual camera device if open.
       */
      ~VirtualCameraSink();

      /**
       * @brief Opens the target v4l2loopback device node and configures output format.
       *
       * This method opens the specified virtual camera device and configures
       * the video format with the given dimensions.
       *
       * @param device_node The system file path to the v4l2loopback device
       *                    (e.g., "/dev/video2").
       * @param width The frame width in pixels.
       * @param height The frame height in pixels.
       *
       * @return true if the device was successfully opened and configured,
       *         false otherwise.
       *
       * @throws V4L2Exception if the device cannot be opened or configured
       *         due to system errors.
       */
      bool Open(const std::string& device_node, uint32_t width, uint32_t height);

      /**
       * @brief Writes an ABGR video frame to the virtual camera stream.
       *
       * This method sends a video frame to the virtual camera device, making
       * it available to applications consuming the virtual camera stream.
       *
       * @param abgr_data Pointer to the ABGR pixel data. The data is expected
       *                  to be in ABGR format with 8 bits per channel.
       * @param width The frame width in pixels. Must match the width set
       *              in Open().
       * @param height The frame height in pixels. Must match the height set
       *               in Open().
       *
       * @return true if the frame was successfully written, false otherwise.
       *
       * @throws V4L2Exception if the write operation fails.
       */
      bool WriteFrame(const uint8_t* abgr_data, uint32_t width, uint32_t height);

      /**
       * @brief Closes the virtual camera node.
       *
       * This method closes the virtual camera device and releases associated
       * resources. The device can be reopened with Open().
       */
      void Close();

      /**
       * @brief Checks if virtual camera output is actively open.
       *
       * @return true if the virtual camera device is open and ready for writing,
       *         false otherwise.
       */
      bool IsOpen() const { return fd_ >= 0; }

    private:
      int fd_{-1};                     ///< File descriptor for the virtual camera device.
      std::string device_node_;        ///< Path to the virtual camera device node.
      uint32_t width_{0};              ///< Current frame width in pixels.
      uint32_t height_{0};             ///< Current frame height in pixels.
  };
} // namespace XCamera::Data::Drivers::V4L2

#endif // XCAMERA_DATA_DRIVERS_V4L2_VIRTUAL_CAMERA_SINK_H_
