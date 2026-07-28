// linux/src/data/processors/geometry/fisheye_corrector.h

#ifndef XCAMERA_DATA_PROCESSORS_FISHEYE_CORRECTOR_H_
#define XCAMERA_DATA_PROCESSORS_FISHEYE_CORRECTOR_H_

#include <cstdint>
#include <vector>

namespace XCamera::Data::Processors::Geometry {
  /**
   * @brief Fast radial distortion correction engine for wide-angle security lenses.
   *
   * Applies barrel/pincushion correction by back-mapping destination pixels using radial
   * distortion models (e.g. k1 parameter) and interpolating source buffer regions.
   */
  class FisheyeCorrector {
    public:
      /**
       * @brief Default constructor.
       */
      FisheyeCorrector() = default;

      /**
       * @brief Default destructor.
       */
      ~FisheyeCorrector() = default;

      /**
       * @brief Enables or disables the wide-angle lens barrel distortion correction filter.
       *
       * @param enable True to enable wide-angle correction, false to disable.
       */
      void SetEnableFisheyeCorrection(bool enable);

      /**
       * @brief Processes an ABGR frame in-place, undistorting wide-angle lens barrel curvature.
       *
       * @param abgr_data Pointer to the raw ABGR frame bytes.
       * @param width Width of the video frame.
       * @param height Height of the video frame.
       */
      void ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height);

    private:
      bool enable_fisheye_correction_{false};  ///< Flag indicating whether wide-angle distortion correction is active.
      std::vector<uint8_t> temp_buffer_;       ///< Internal temporary frame buffer used during correction mapping.
  };
} // namespace XCamera::Data::Processors::Geometry

#endif // XCAMERA_DATA_PROCESSORS_FISHEYE_CORRECTOR_H_
