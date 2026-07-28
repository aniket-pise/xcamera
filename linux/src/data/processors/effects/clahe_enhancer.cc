// linux/src/data/processors/effects/clahe_enhancer.cc

#include <algorithm>
#include <cstring>

#include "clahe_enhancer.h"

namespace XCamera::Data::Processors::Effects {
  /**
   * @brief Enables or disables night-vision CLAHE contrast enhancement.
   *
   * @param enable True to enable night-vision filter, false to disable.
   */
  void ClaheEnhancer::SetEnableNightVision(bool enable) {
    enable_night_vision_ = enable;
  }

  /**
   * @brief Processes an ABGR frame in-place, equalizing luminance histograms to boost dark details.
   *
   * @param abgr_data Pointer to the raw ABGR frame bytes.
   * @param width Width of the video frame.
   * @param height Height of the video frame.
   */
  void ClaheEnhancer::ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0 || !enable_night_vision_) return;

    size_t total_pixels = width * height;
    uint32_t hist[256] = {0};

    // Step 1: Build 256-bin luminance histogram
    for (size_t i = 0; i < total_pixels; ++i) {
      size_t idx = i * 4;
      uint8_t b = abgr_data[idx];
      uint8_t g = abgr_data[idx + 1];
      uint8_t r = abgr_data[idx + 2];
      uint8_t lum = static_cast<uint8_t>((r * 299 + g * 587 + b * 114) / 1000);
      hist[lum]++;
    }

    // Step 2: Compute Cumulative Distribution Function (CDF)
    uint32_t cdf[256] = {0};
    uint32_t cumulative = 0;
    uint32_t cdf_min = 0;
    bool found_min = false;

    for (int i = 0; i < 256; ++i) {
      cumulative += hist[i];
      cdf[i] = cumulative;
      if (!found_min && cumulative > 0) {
        cdf_min = cumulative;
        found_min = true;
      }
    }

    if (total_pixels == cdf_min) return;

    // Step 3: Equalize pixels using CDF mapping lookup table
    uint8_t lut[256];
    for (int i = 0; i < 256; ++i) {
      double norm = static_cast<double>(cdf[i] - cdf_min) / (total_pixels - cdf_min);
      lut[i] = static_cast<uint8_t>(std::clamp(norm * 255.0, 0.0, 255.0));
    }

    for (size_t i = 0; i < total_pixels; ++i) {
      size_t idx = i * 4;
      uint8_t b = abgr_data[idx];
      uint8_t g = abgr_data[idx + 1];
      uint8_t r = abgr_data[idx + 2];

      uint8_t old_lum = static_cast<uint8_t>((r * 299 + g * 587 + b * 114) / 1000);
      uint8_t new_lum = lut[old_lum];

      if (old_lum > 0) {
        double scale = static_cast<double>(new_lum) / old_lum;
        abgr_data[idx] = static_cast<uint8_t>(std::clamp(b * scale, 0.0, 255.0));
        abgr_data[idx + 1] = static_cast<uint8_t>(std::clamp(g * scale, 0.0, 255.0));
        abgr_data[idx + 2] = static_cast<uint8_t>(std::clamp(r * scale, 0.0, 255.0));
      }
    }
  }
} // namespace XCamera::Data::Processors::Effects
