// linux/src/data/processors/assist/motion_detector.h

#ifndef XCAMERA_DATA_PROCESSORS_MOTION_DETECTOR_H_
#define XCAMERA_DATA_PROCESSORS_MOTION_DETECTOR_H_

#include <cstdint>
#include <vector>

namespace XCamera::Data::Processors::Assist {
  /**
   * @brief Fast C++ luminance frame differencing motion detector engine.
   *
   * This class compares consecutive subsampled gray-level frames to calculate the
   * percentage of changed pixels. It is useful for security motion triggers or automated recording.
   */
  class MotionDetector {
    public:
      /**
       * @brief Constructor that configures pixel differencing sensitivity.
       *
       * @param threshold Sensitivity threshold value between 1 and 255.
       */
      explicit MotionDetector(uint8_t threshold = 25);

      /**
       * @brief Default destructor.
       */
      ~MotionDetector() = default;

      /**
       * @brief Configures pixel differencing sensitivity threshold (1 to 255).
       *
       * @param threshold New sensitivity threshold.
       */
      void SetThreshold(uint8_t threshold);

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
      double ProcessFrame(const uint8_t* abgr_data, uint32_t width, uint32_t height);

      /**
       * @brief Resets history state by clearing the previous frame buffer.
       */
      void Reset();

    private:
      uint8_t threshold_;                         ///< Luminance difference sensitivity threshold.
      std::vector<uint8_t> previous_gray_buffer_; ///< Subsampled grayscale data from the previous frame.
  };
} // namespace XCamera::Data::Processors::Assist

#endif // XCAMERA_DATA_PROCESSORS_MOTION_DETECTOR_H_
