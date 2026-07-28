// linux/src/data/processors/geometry/digital_zoom_engine.cc

#include <algorithm>
#include <cstring>
#include <libyuv.h>

#include "digital_zoom_engine.h"

namespace XCamera::Data::Processors::Geometry {
  /**
   * @brief Configures the digital zoom multiplier level (1.0x to 8.0x).
   *
   * @param zoom The target zoom level multiplier.
   */
  void DigitalZoomEngine::SetZoomLevel(double zoom) {
    zoom_level_ = std::clamp(zoom, 1.0, 8.0);
  }

  /**
   * @brief Configures horizontal and vertical pan offsets.
   *
   * @param pan_x Horizontal pan offset from -1.0 (left) to 1.0 (right).
   * @param pan_y Vertical pan offset from -1.0 (top) to 1.0 (bottom).
   */
  void DigitalZoomEngine::SetPanOffset(double pan_x, double pan_y) {
    pan_x_ = std::clamp(pan_x, -1.0, 1.0);
    pan_y_ = std::clamp(pan_y, -1.0, 1.0);
  }

  /**
   * @brief Processes an ABGR frame in-place, sub-cropping and scaling based on zoom level.
   *
   * @param abgr_data Pointer to the raw ABGR frame bytes.
   * @param width Width of the video frame.
   * @param height Height of the video frame.
   */
  void DigitalZoomEngine::ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0 || zoom_level_ <= 1.001) return;

    uint32_t crop_w = static_cast<uint32_t>(width / zoom_level_);
    uint32_t crop_h = static_cast<uint32_t>(height / zoom_level_);

    uint32_t max_x = width - crop_w;
    uint32_t max_y = height - crop_h;

    uint32_t crop_x = static_cast<uint32_t>((max_x / 2.0) + (pan_x_ * (max_x / 2.0)));
    uint32_t crop_y = static_cast<uint32_t>((max_y / 2.0) + (pan_y_ * (max_y / 2.0)));

    crop_x = std::min(crop_x, max_x);
    crop_y = std::min(crop_y, max_y);

    size_t frame_size = width * height * 4;
    if (temp_buffer_.size() < frame_size) {
      temp_buffer_.resize(frame_size);
    }

    // Copy full frame to temp buffer
    std::memcpy(temp_buffer_.data(), abgr_data, frame_size);

    const uint8_t* src_crop = temp_buffer_.data() + (crop_y * width + crop_x) * 4;

    // Scale sub-crop region to full dimensions using libyuv
    libyuv::ARGBScale(
      src_crop,
      width * 4,
      crop_w,
      crop_h,
      abgr_data,
      width * 4,
      width,
      height,
      libyuv::kFilterBilinear
    );
  }
} // namespace XCamera::Data::Processors::Geometry
