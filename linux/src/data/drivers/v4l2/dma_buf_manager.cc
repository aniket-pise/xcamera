// linux/src/data/drivers/v4l2/dma_buf_manager.cc

#include <cstring>
#include <fcntl.h>
#include <linux/videodev2.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include "dma_buf_manager.h"

namespace XCamera::Data::Drivers::V4L2 {
  /**
   * @brief Exports a V4L2 buffer index to a Linux DMA-BUF file descriptor.
   *
   * This method uses the VIDIOC_EXPBUF ioctl to export a V4L2 buffer
   * as a DMA-BUF file descriptor. The exported buffer can be used for
   * zero-copy sharing with other devices or processes.
   *
   * @param device_fd The open file descriptor for the V4L2 device.
   * @param buffer_index The index of the V4L2 buffer to export.
   *
   * @return A valid DMA-BUF file descriptor on success, or -1 on failure.
   */
  int DmaBufManager::ExportDmaBuf(int device_fd, uint32_t buffer_index) {
    // Validate the device file descriptor.
    if (device_fd < 0) return -1;

    // Prepare the export buffer structure.
    struct v4l2_exportbuffer expbuf;
    std::memset(&expbuf, 0, sizeof(expbuf));

    // Set up the export parameters.
    expbuf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;   // Buffer type (video capture).
    expbuf.index = buffer_index;                 // Index of the buffer to export.
    expbuf.flags = O_CLOEXEC | O_RDWR;           // Close-on-exec and read-write flags.

    // Execute the VIDIOC_EXPBUF ioctl to export the buffer.
    if (ioctl(device_fd, VIDIOC_EXPBUF, &expbuf) < 0) {
      return -1;
    }

    // Return the exported DMA-BUF file descriptor.
    return expbuf.fd;
  }
} // namespace XCamera::Data::Drivers::V4L2
