// linux/src/data/processors/geometry/fisheye_corrector.cc

#include "fisheye_corrector.h"

#include <cmath>
#include <cstring>

namespace XCamera::Data::Processors::Geometry {
  /**
   * @brief Enables or disables the wide-angle lens barrel distortion correction filter.
   *
   * @param enable True to enable wide-angle correction, false to disable.
   */
  void FisheyeCorrector::SetEnableFisheyeCorrection(bool enable) {
    enable_fisheye_correction_ = enable;
  }

  /**
   * @brief Processes an ABGR frame in-place, undistorting wide-angle lens barrel curvature.
   *
   * @param abgr_data Pointer to the raw ABGR frame bytes.
   * @param width Width of the video frame.
   * @param height Height of the video frame.
   */
  void FisheyeCorrector::ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0 || !enable_fisheye_correction_) return;

    size_t frame_bytes = width * height * 4;
    if (temp_buffer_.size() < frame_bytes) {
      temp_buffer_.resize(frame_bytes);
    }

    std::memcpy(temp_buffer_.data(), abgr_data, frame_bytes);

    double cx = width / 2.0;
    double cy = height / 2.0;
    double k1 = -0.25; // Radial barrel distortion correction coefficient

    for (uint32_t y = 0; y < height; ++y) {
      double ny = (y - cy) / cy;
      for (uint32_t x = 0; x < width; ++x) {
        double nx = (x - cx) / cx;
        double r2 = nx * nx + ny * ny;
        double dist = 1.0 + k1 * r2;

        int src_x = static_cast<int>(cx + (nx * dist) * cx);
        int src_y = static_cast<int>(cy + (ny * dist) * cy);

        size_t dst_idx = (y * width + x) * 4;

        if (src_x >= 0 && src_x < static_cast<int>(width) && src_y >= 0 && src_y < static_cast<int>(height)) {
          size_t src_idx = (src_y * width + src_x) * 4;
          abgr_data[dst_idx] = temp_buffer_[src_idx];
          abgr_data[dst_idx + 1] = temp_buffer_[src_idx + 1];
          abgr_data[dst_idx + 2] = temp_buffer_[src_idx + 2];
          abgr_data[dst_idx + 3] = temp_buffer_[src_idx + 3];
        } else {
          // Out of bounds - transparent black
          abgr_data[dst_idx] = 0x00;
          abgr_data[dst_idx + 1] = 0x00;
          abgr_data[dst_idx + 2] = 0x00;
          abgr_data[dst_idx + 3] = 0xFF;
        }
      }
    }
  }
} // namespace XCamera::Data::Processors::Geometry
