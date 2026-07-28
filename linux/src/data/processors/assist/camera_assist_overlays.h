// linux/src/data/processors/assist/camera_assist_overlays.h

#ifndef XCAMERA_DATA_PROCESSORS_CAMERA_ASSIST_OVERLAYS_H_
#define XCAMERA_DATA_PROCESSORS_CAMERA_ASSIST_OVERLAYS_H_

#include <cstdint>

namespace XCamera::Data::Processors::Assist {
  /**
   * @brief Real-time professional camera assist overlays engine.
   *
   * This class processes raw camera frames to apply focus peaking highlights (cyan outlines
   * on high-contrast edges) and zebra stripes overlay on overexposed regions (>94% luminance).
   */
  class CameraAssistOverlays {
    public:
      /**
       * @brief Default constructor.
       */
      CameraAssistOverlays() = default;

      /**
       * @brief Default destructor.
       */
      ~CameraAssistOverlays() = default;

      /**
       * @brief Enables or disables the Focus Peaking overlay.
       *
       * @param enable True to enable Focus Peaking, false to disable.
       */
      void SetEnableFocusPeaking(bool enable);

      /**
       * @brief Enables or disables the Zebra Stripes overlay.
       *
       * @param enable True to enable Zebra Stripes, false to disable.
       */
      void SetEnableZebraStripes(bool enable);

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
      void ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height);

    private:
      bool enable_focus_peaking_{false}; ///< Focus Peaking activation state flag.
      bool enable_zebra_stripes_{false}; ///< Zebra Stripes activation state flag.
      uint32_t frame_counter_{0};         ///< Counter used for animating Zebra Stripes.
  };
} // namespace XCamera::Data::Processors::Assist

#endif // XCAMERA_DATA_PROCESSORS_CAMERA_ASSIST_OVERLAYS_H_
