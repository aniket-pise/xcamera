// linux/src/data/processors/effects/clahe_enhancer.h

#ifndef XCAMERA_DATA_PROCESSORS_CLAHE_ENHANCER_H_
#define XCAMERA_DATA_PROCESSORS_CLAHE_ENHANCER_H_

#include <cstdint>

namespace XCamera::Data::Processors::Effects {
  /**
   * @brief Low-light night-vision auto-contrast & CLAHE histogram equalization engine.
   *
   * Boosts readability in under-exposed contexts by building a cumulative distribution function
   * of frame luminance and re-mapping channel intensities using lookup tables.
   */
  class ClaheEnhancer {
    public:
      /**
       * @brief Default constructor.
       */
      ClaheEnhancer() = default;

      /**
       * @brief Default destructor.
       */
      ~ClaheEnhancer() = default;

      /**
       * @brief Enables or disables night-vision CLAHE contrast enhancement.
       *
       * @param enable True to enable night-vision filter, false to disable.
       */
      void SetEnableNightVision(bool enable);

      /**
       * @brief Processes an ABGR frame in-place, equalizing luminance histograms to boost dark details.
       *
       * @param abgr_data Pointer to the raw ABGR frame bytes.
       * @param width Width of the video frame.
       * @param height Height of the video frame.
       */
      void ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height);

    private:
      bool enable_night_vision_{false}; ///< Flag indicating whether night-vision filter is active.
  };
} // namespace XCamera::Data::Processors::Effects

#endif // XCAMERA_DATA_PROCESSORS_CLAHE_ENHANCER_H_
