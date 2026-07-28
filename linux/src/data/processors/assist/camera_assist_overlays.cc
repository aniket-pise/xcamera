// linux/src/data/processors/assist/camera_assist_overlays.cc

#include <cmath>
#include <cstdlib>

#include "camera_assist_overlays.h"

namespace XCamera::Data::Processors::Assist {
  /**
   * @brief Enables or disables the Focus Peaking overlay.
   *
   * @param enable True to enable Focus Peaking, false to disable.
   */
  void CameraAssistOverlays::SetEnableFocusPeaking(bool enable) {
    enable_focus_peaking_ = enable;
  }

  /**
   * @brief Enables or disables the Zebra Stripes overlay.
   *
   * @param enable True to enable Zebra Stripes, false to disable.
   */
  void CameraAssistOverlays::SetEnableZebraStripes(bool enable) {
    enable_zebra_stripes_ = enable;
  }

  /**
   * @brief Processes an ABGR frame in-place to apply overlays.
   *
   * Scans the frame for luminance and edge gradients to draw focus peaking outlines and
   * dynamic diagonal zebra stripes pattern on overexposed areas.
   *
   * @param abgr_data Pointer to the raw ABGR image data buffer.
   * @param width Width of the frame in pixels.
   * @param height Height of the frame in pixels.
   */
  void CameraAssistOverlays::ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0) return;
    if (!enable_focus_peaking_ && !enable_zebra_stripes_) return;

    frame_counter_++;
    uint32_t stripe_offset = (frame_counter_ / 2) % 16;

    // Fast luminance calculation & Sobel edge detection for focus peaking
    for (uint32_t y = 1; y < height - 1; ++y) {
      for (uint32_t x = 1; x < width - 1; ++x) {
        size_t idx = (y * width + x) * 4;
        uint8_t b = abgr_data[idx];
        uint8_t g = abgr_data[idx + 1];
        uint8_t r = abgr_data[idx + 2];
        uint8_t lum = static_cast<uint8_t>((r * 299 + g * 587 + b * 114) / 1000);

        // Zebra Stripes on overexposed highlight areas (>94% luminance)
        if (enable_zebra_stripes_ && lum > 240) {
          if (((x + y + stripe_offset) / 8) % 2 == 0) {
            // Draw dark zebra stripe line
            abgr_data[idx] = 0x00;     // B
            abgr_data[idx + 1] = 0x00; // G
            abgr_data[idx + 2] = 0x00; // R
            continue;
          }
        }

        // Focus Peaking on high-contrast sharp edges
        if (enable_focus_peaking_) {
          size_t right_idx = (y * width + (x + 1)) * 4;
          size_t bottom_idx = ((y + 1) * width + x) * 4;

          uint8_t right_lum = static_cast<uint8_t>((abgr_data[right_idx + 2] * 299 + abgr_data[right_idx + 1] * 587 + abgr_data[right_idx] * 114) / 1000);
          uint8_t bottom_lum = static_cast<uint8_t>((abgr_data[bottom_idx + 2] * 299 + abgr_data[bottom_idx + 1] * 587 + abgr_data[bottom_idx] * 114) / 1000);

          int diff = std::abs(static_cast<int>(lum) - static_cast<int>(right_lum)) + std::abs(static_cast<int>(lum) - static_cast<int>(bottom_lum));

          if (diff > 55) {
            // Highlight sharp edge in neon cyan (0xFF, 0xFF, 0x00)
            abgr_data[idx] = 0xFF;     // B (Cyan)
            abgr_data[idx + 1] = 0xFF; // G
            abgr_data[idx + 2] = 0x00; // R
          }
        }
      }
    }
  }
} // namespace XCamera::Data::Processors::Assist
