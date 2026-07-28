// linux/src/data/processors/geometry/digital_zoom_engine.h

#ifndef XCAMERA_DATA_PROCESSORS_DIGITAL_ZOOM_ENGINE_H_
#define XCAMERA_DATA_PROCESSORS_DIGITAL_ZOOM_ENGINE_H_

#include <cstdint>
#include <vector>

namespace XCamera::Data::Processors::Geometry {
  /**
   * @brief Smooth SIMD digital zoom and pan sub-rectangle cropping engine.
   *
   * Extracts a sub-rectangle crop from the camera frame and scales it back to full
   * dimensions using bilinear filtering from libyuv.
   */
  class DigitalZoomEngine {
    public:
      /**
       * @brief Default constructor.
       */
      DigitalZoomEngine() = default;

      /**
       * @brief Default destructor.
       */
      ~DigitalZoomEngine() = default;

      /**
       * @brief Configures the digital zoom multiplier level (1.0x to 8.0x).
       *
       * @param zoom The target zoom level multiplier.
       */
      void SetZoomLevel(double zoom);

      /**
       * @brief Configures horizontal and vertical pan offsets.
       *
       * @param pan_x Horizontal pan offset from -1.0 (left) to 1.0 (right).
       * @param pan_y Vertical pan offset from -1.0 (top) to 1.0 (bottom).
       */
      void SetPanOffset(double pan_x, double pan_y);

      /**
       * @brief Processes an ABGR frame in-place, sub-cropping and scaling based on zoom level.
       *
       * @param abgr_data Pointer to the raw ABGR frame bytes.
       * @param width Width of the video frame.
       * @param height Height of the video frame.
       */
      void ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height);

    private:
      double zoom_level_{1.0};            ///< Current digital zoom level multiplier.
      double pan_x_{0.0};                 ///< Current horizontal pan offset (-1.0 to 1.0).
      double pan_y_{0.0};                 ///< Current vertical pan offset (-1.0 to 1.0).
      std::vector<uint8_t> temp_buffer_;  ///< Internal temporary buffer used during scaling.
  };
} // namespace XCamera::Data::Processors::Geometry

#endif // XCAMERA_DATA_PROCESSORS_DIGITAL_ZOOM_ENGINE_H_
