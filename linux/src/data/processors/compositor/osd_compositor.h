// linux/src/data/processors/compositor/osd_compositor.h

#ifndef XCAMERA_DATA_PROCESSORS_OSD_COMPOSITOR_H_
#define XCAMERA_DATA_PROCESSORS_OSD_COMPOSITOR_H_

#include <cstdint>
#include <string>

namespace XCamera::Data::Processors::Compositor {
  /**
   * @brief High-speed zero-dependency C++ OSD (On-Screen Display) compositor.
   *
   * Burns microsecond-accurate clock timestamps and/or text watermarks directly onto
   * video frame buffers in-place using an embedded pixel font.
   */
  class OsdCompositor {
    public:
      /**
       * @brief Constructor initializes default values.
       */
      OsdCompositor();

      /**
       * @brief Default destructor.
       */
      ~OsdCompositor() = default;

      /**
       * @brief Sets the watermark text to be composited onto frames.
       *
       * @param text String containing the watermark text.
       */
      void SetWatermarkText(const std::string& text);

      /**
       * @brief Enables or disables rendering the current system timestamp.
       *
       * @param enable True to render timestamps, false to suppress them.
       */
      void SetEnableTimestamp(bool enable);
      
      /**
       * @brief Burns OSD watermark text and microsecond timestamp directly into ABGR image data in-place.
       *
       * @param abgr_data Pointer to the raw ABGR frame bytes.
       * @param width Width of the video frame.
       * @param height Height of the video frame.
       */
      void ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height);

    private:
      /**
       * @brief Low-level utility to draw characters using the embedded 5x7 font.
       *
       * @param abgr_data Pointer to the target image data buffer.
       * @param width Frame width.
       * @param height Frame height.
       * @param text The text string to draw.
       * @param start_x Starting X-coordinate offset.
       * @param start_y Starting Y-coordinate offset.
       */
      void DrawText(
        uint8_t* abgr_data,
        uint32_t width,
        uint32_t height,
        const std::string& text,
        uint32_t start_x,
        uint32_t start_y
      );

      std::string text_watermark_;   ///< Configured text watermark string.
      bool enable_timestamp_{false}; ///< Flag indicating if timestamp rendering is enabled.
  };
} // namespace XCamera::Data::Processors::Compositor

#endif // XCAMERA_DATA_PROCESSORS_OSD_COMPOSITOR_H_
