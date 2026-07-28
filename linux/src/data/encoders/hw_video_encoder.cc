// linux/src/data/encoders/hw_video_encoder.cc

#include <fcntl.h>
#include <unistd.h>
#include <string>

#include "hw_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Detects the best available hardware encoder on the system.
   *
   * This method probes the system for supported hardware encoding
   * interfaces in order of preference:
   * 1. VA-API (Video Acceleration API) via /dev/dri/renderD*
   * 2. V4L2 M2M (Memory-to-Memory) hardware encoder devices
   * 3. Software encoder fallback
   *
   * VA-API is typically available on Intel and AMD GPUs, while V4L2 M2M
   * is commonly found on ARM platforms (Raspberry Pi, Rockchip, etc.)
   * and some embedded systems.
   *
   * @return The detected HardwareCodecType:
   *         - VaApi if VA-API render node is available
   *         - V4L2M2M if a V4L2 memory-to-memory encoder is found
   *         - Software if no hardware encoder is detected
   */
  HardwareCodecType HwVideoEncoder::DetectBestAvailableEncoder() {
    // Step 1: Check for VA-API render nodes (/dev/dri/renderD128-135).
    // VA-API is the preferred encoder on Intel/AMD systems.
    for (int i = 128; i <= 135; ++i) {
      std::string path = "/dev/dri/renderD" + std::to_string(i);
      int fd = ::open(path.c_str(), O_RDWR);
      if (fd >= 0) {
        ::close(fd);
        return HardwareCodecType::VaApi;
      }
    }

    // Step 2: Check for V4L2 M2M hardware encoder nodes.
    // V4L2 M2M devices are typically found at /dev/video10-20
    // or via /dev/video-enc symlinks on some systems.
    for (int i = 10; i <= 20; ++i) {
      std::string path = "/dev/video" + std::to_string(i);
      int vfd = ::open(path.c_str(), O_RDWR);
      if (vfd >= 0) {
        ::close(vfd);
        return HardwareCodecType::V4L2M2M;
      }
    }

    // Step 3: Fallback to OpenH264 Software Encoder.
    // This is the most compatible option but uses CPU for encoding.
    return HardwareCodecType::Software;
  }
} // namespace XCamera::Data::Encoders
