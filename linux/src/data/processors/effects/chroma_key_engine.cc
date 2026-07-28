// linux/src/data/processors/effects/chroma_key_engine.cc

#include <cstddef>

#include "chroma_key_engine.h"

namespace XCamera::Data::Processors::Effects {
  /**
   * @brief Enables or disables the chroma key background removal filter.
   *
   * @param enable True to enable chroma keying, false to disable.
   */
  void ChromaKeyEngine::SetEnableChromaKey(bool enable) {
    enable_chroma_key_ = enable;
  }

  /**
   * @brief Processes an ABGR frame in-place, keying out green screen pixels to transparent black.
   *
   * @param abgr_data Pointer to the raw ABGR frame bytes.
   * @param width Width of the video frame.
   * @param height Height of the video frame.
   */
  void ChromaKeyEngine::ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0 || !enable_chroma_key_) return;

    size_t total_pixels = width * height;

    for (size_t i = 0; i < total_pixels; ++i) {
      size_t idx = i * 4;
      uint8_t b = abgr_data[idx];
      uint8_t g = abgr_data[idx + 1];
      uint8_t r = abgr_data[idx + 2];

      // Green screen detection condition: Green is significantly higher than Red and Blue
      if (g > 80 && g > (r + 35) && g > (b + 35)) {
        // Set transparent black
        abgr_data[idx] = 0x00;     // B
        abgr_data[idx + 1] = 0x00; // G
        abgr_data[idx + 2] = 0x00; // R
        abgr_data[idx + 3] = 0x00; // A
      }
    }
  }
} // namespace XCamera::Data::Processors::Effects
