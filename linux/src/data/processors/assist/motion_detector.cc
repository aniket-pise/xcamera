// linux/src/data/processors/assist/motion_detector.cc

#include <cmath>
#include <cstdlib>

#include "motion_detector.h"

namespace XCamera::Data::Processors::Assist {
  /**
   * @brief Constructor that configures pixel differencing sensitivity.
   *
   * @param threshold Sensitivity threshold value between 1 and 255.
   */
  MotionDetector::MotionDetector(uint8_t threshold) : threshold_(threshold) {}

  /**
   * @brief Configures pixel differencing sensitivity threshold (1 to 255).
   *
   * @param threshold New sensitivity threshold.
   */
  void MotionDetector::SetThreshold(uint8_t threshold) {
    threshold_ = threshold;
  }

  /**
   * @brief Resets history state by clearing the previous frame buffer.
   */
  void MotionDetector::Reset() {
    previous_gray_buffer_.clear();
  }

  /**
   * @brief Processes an ABGR frame and returns the calculated motion score percentage.
   *
   * Subsamples the input frame, calculates the luminance of each pixel, and compares
   * it to the corresponding pixel of the previous frame.
   *
   * @param abgr_data Pointer to the raw ABGR frame buffer.
   * @param width Width of the frame in pixels.
   * @param height Height of the frame in pixels.
   * @return Calculated motion score percentage from 0.0 to 100.0%.
   */
  double MotionDetector::ProcessFrame(const uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0) return 0.0;

    // Subsample frame by 4x4 grid step for high speed differencing
    uint32_t step = 4;
    uint32_t sub_w = width / step;
    uint32_t sub_h = height / step;
    size_t num_pixels = sub_w * sub_h;

    std::vector<uint8_t> current_gray;
    current_gray.reserve(num_pixels);

    for (uint32_t y = 0; y < height; y += step) {
      for (uint32_t x = 0; x < width; x += step) {
        size_t idx = (y * width + x) * 4;
        uint8_t b = abgr_data[idx];
        uint8_t g = abgr_data[idx + 1];
        uint8_t r = abgr_data[idx + 2];
        uint8_t gray = static_cast<uint8_t>((r * 299 + g * 587 + b * 114) / 1000);
        current_gray.push_back(gray);
      }
    }

    if (previous_gray_buffer_.size() != current_gray.size()) {
      previous_gray_buffer_ = std::move(current_gray);
      return 0.0;
    }

    size_t changed_pixels = 0;
    for (size_t i = 0; i < current_gray.size(); ++i) {
      int diff = std::abs(static_cast<int>(current_gray[i]) - static_cast<int>(previous_gray_buffer_[i]));
      if (diff > threshold_) {
        changed_pixels++;
      }
    }

    previous_gray_buffer_ = std::move(current_gray);
    return (static_cast<double>(changed_pixels) / static_cast<double>(num_pixels)) * 100.0;
  }
} // namespace XCamera::Data::Processors::Assist
