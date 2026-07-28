// linux/src/data/drivers/v4l2/dma_buf_manager.h

#ifndef XCAMERA_DATA_DRIVERS_V4L2_DMA_BUF_MANAGER_H_
#define XCAMERA_DATA_DRIVERS_V4L2_DMA_BUF_MANAGER_H_

#include <cstdint>

namespace XCamera::Data::Drivers::V4L2 {
  /**
   * @brief Native Linux V4L2 DMA-BUF memory exporter using VIDIOC_EXPBUF ioctl.
   *
   * This class provides functionality to export V4L2 video buffers as
   * DMA-BUF file descriptors. DMA-BUF is a Linux kernel mechanism for
   * sharing buffer memory between devices and processes, enabling zero-copy
   * data transfer.
   *
   * DMA-BUF export is useful for:
   * - Sharing video frames with GPU or other hardware accelerators
   * - Zero-copy video processing and encoding
   * - Efficient memory sharing between camera and display subsystems
   * - Reducing memory bandwidth and CPU overhead
   *
   * The exported file descriptors can be used with other Linux subsystems
   * such as DRM, V4L2, or video encoders.
   */
  class DmaBufManager {
    public:
      /**
       * @brief Default constructor.
       */
      DmaBufManager() = default;

      /**
       * @brief Default destructor.
       */
      ~DmaBufManager() = default;

      /**
       * @brief Exports a V4L2 buffer index to a Linux DMA-BUF file descriptor.
       *
       * This method uses the VIDIOC_EXPBUF ioctl to export a V4L2 buffer
       * as a DMA-BUF file descriptor. The caller is responsible for closing
       * the file descriptor when it is no longer needed.
       *
       * @param device_fd The open file descriptor for the V4L2 device.
       * @param buffer_index The index of the V4L2 buffer to export.
       *
       * @return A valid DMA-BUF file descriptor on success, or -1 on failure.
       *
       * @throws V4L2Exception if the export operation fails due to invalid
       *         parameters or device errors.
       */
      static int ExportDmaBuf(int device_fd, uint32_t buffer_index);
  };
} // namespace XCamera::Data::Drivers::V4L2

#endif // XCAMERA_DATA_DRIVERS_V4L2_DMA_BUF_MANAGER_H_
