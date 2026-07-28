// linux/src/data/processors/compositor/osd_compositor.cc

#include <ctime>
#include <cstdio>
#include <cstring>
#include <sys/time.h>

#include "osd_compositor.h"

namespace XCamera::Data::Processors::Compositor {
  // Simple embedded 5x7 ASCII bitmap font (ASCII 32 to 127)
  static const uint8_t font5x7[][5] = {
    {0x00, 0x00, 0x00, 0x00, 0x00}, // ' ' (32)
    {0x00, 0x00, 0x5f, 0x00, 0x00}, // '!'
    {0x00, 0x07, 0x00, 0x07, 0x00}, // '"'
    {0x14, 0x7f, 0x14, 0x7f, 0x14}, // '#'
    {0x24, 0x2a, 0x7f, 0x2a, 0x12}, // '$'
    {0x23, 0x13, 0x08, 0x64, 0x62}, // '%'
    {0x36, 0x49, 0x55, 0x22, 0x50}, // '&'
    {0x00, 0x05, 0x03, 0x00, 0x00}, // '''
    {0x00, 0x1c, 0x22, 0x41, 0x00}, // '('
    {0x00, 0x41, 0x22, 0x1c, 0x00}, // ')'
    {0x14, 0x08, 0x3e, 0x08, 0x14}, // '*'
    {0x08, 0x08, 0x3e, 0x08, 0x08}, // '+'
    {0x00, 0x50, 0x30, 0x00, 0x00}, // ','
    {0x08, 0x08, 0x08, 0x08, 0x08}, // '-'
    {0x00, 0x60, 0x60, 0x00, 0x00}, // '.'
    {0x20, 0x10, 0x08, 0x04, 0x02}, // '/'
    {0x3e, 0x51, 0x49, 0x45, 0x3e}, // '0' (48)
    {0x00, 0x42, 0x7f, 0x40, 0x00}, // '1'
    {0x42, 0x61, 0x51, 0x49, 0x46}, // '2'
    {0x21, 0x41, 0x45, 0x4b, 0x31}, // '3'
    {0x18, 0x14, 0x12, 0x7f, 0x10}, // '4'
    {0x27, 0x45, 0x45, 0x45, 0x39}, // '5'
    {0x3c, 0x4a, 0x49, 0x49, 0x30}, // '6'
    {0x01, 0x71, 0x09, 0x05, 0x03}, // '7'
    {0x36, 0x49, 0x49, 0x49, 0x36}, // '8'
    {0x06, 0x49, 0x49, 0x29, 0x1e}, // '9'
    {0x00, 0x36, 0x36, 0x00, 0x00}, // ':' (58)
    {0x00, 0x56, 0x36, 0x00, 0x00}, // ';'
    {0x08, 0x14, 0x22, 0x41, 0x00}, // '<'
    {0x14, 0x14, 0x14, 0x14, 0x14}, // '='
    {0x00, 0x41, 0x22, 0x14, 0x08}, // '>'
    {0x02, 0x01, 0x51, 0x09, 0x06}, // '?'
    {0x32, 0x49, 0x79, 0x41, 0x3e}, // '@'
    {0x7e, 0x11, 0x11, 0x11, 0x7e}, // 'A' (65)
    {0x7f, 0x49, 0x49, 0x49, 0x36}, // 'B'
    {0x3e, 0x41, 0x41, 0x41, 0x22}, // 'C'
    {0x7f, 0x41, 0x41, 0x22, 0x1c}, // 'D'
    {0x7f, 0x49, 0x49, 0x49, 0x41}, // 'E'
    {0x7f, 0x09, 0x09, 0x09, 0x01}, // 'F'
    {0x3e, 0x41, 0x49, 0x49, 0x7a}, // 'G'
    {0x7f, 0x08, 0x08, 0x08, 0x7f}, // 'H'
    {0x00, 0x41, 0x7f, 0x41, 0x00}, // 'I'
    {0x20, 0x40, 0x41, 0x3f, 0x01}, // 'J'
    {0x7f, 0x08, 0x14, 0x22, 0x41}, // 'K'
    {0x7f, 0x40, 0x40, 0x40, 0x40}, // 'L'
    {0x7f, 0x02, 0x0c, 0x02, 0x7f}, // 'M'
    {0x7f, 0x04, 0x08, 0x10, 0x7f}, // 'N'
    {0x3e, 0x41, 0x41, 0x41, 0x3e}, // 'O'
    {0x7f, 0x09, 0x09, 0x09, 0x06}, // 'P'
    {0x3e, 0x41, 0x51, 0x21, 0x5e}, // 'Q'
    {0x7f, 0x09, 0x19, 0x29, 0x46}, // 'R'
    {0x46, 0x49, 0x49, 0x49, 0x31}, // 'S'
    {0x01, 0x01, 0x7f, 0x01, 0x01}, // 'T'
    {0x3f, 0x40, 0x40, 0x40, 0x3f}, // 'U'
    {0x1f, 0x20, 0x40, 0x20, 0x1f}, // 'V'
    {0x3f, 0x40, 0x38, 0x40, 0x3f}, // 'W'
    {0x63, 0x14, 0x08, 0x14, 0x63}, // 'X'
    {0x07, 0x08, 0x70, 0x08, 0x07}, // 'Y'
    {0x61, 0x51, 0x49, 0x45, 0x43}, // 'Z'
  };

  /**
   * @brief Constructor initializes default values.
   */
  OsdCompositor::OsdCompositor() = default;

  /**
   * @brief Sets the watermark text to be composited onto frames.
   *
   * @param text String containing the watermark text.
   */
  void OsdCompositor::SetWatermarkText(const std::string& text) {
    text_watermark_ = text;
  }

  /**
   * @brief Enables or disables rendering the current system timestamp.
   *
   * @param enable True to render timestamps, false to suppress them.
   */
  void OsdCompositor::SetEnableTimestamp(bool enable) {
    enable_timestamp_ = enable;
  }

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
  void OsdCompositor::DrawText(uint8_t* abgr_data, uint32_t width, uint32_t height, const std::string& text, uint32_t start_x, uint32_t start_y) {
    uint32_t cur_x = start_x;
    uint32_t scale = 2; // 2x text scale for crisp readability

    for (char c : text) {
      if (c < 32 || c > 90) c = ' ';
      size_t char_idx = static_cast<size_t>(c - 32);

      for (int col = 0; col < 5; ++col) {
        uint8_t line = font5x7[char_idx][col];
        for (int row = 0; row < 7; ++row) {
          if (line & (1 << row)) {
            for (uint32_t sy = 0; sy < scale; ++sy) {
              for (uint32_t sx = 0; sx < scale; ++sx) {
                uint32_t px = cur_x + col * scale + sx;
                uint32_t py = start_y + row * scale + sy;
                if (px < width && py < height) {
                  size_t idx = (py * width + px) * 4;
                  // Bright amber text with solid opacity
                  abgr_data[idx] = 0x00;     // B
                  abgr_data[idx + 1] = 0xD7; // G
                  abgr_data[idx + 2] = 0xFF; // R
                  abgr_data[idx + 3] = 0xFF; // A
                }
              }
            }
          }
        }
      }
      cur_x += 6 * scale;
    }
  }

  /**
   * @brief Burns OSD watermark text and microsecond timestamp directly into ABGR image data in-place.
   *
   * @param abgr_data Pointer to the raw ABGR frame bytes.
   * @param width Width of the video frame.
   * @param height Height of the video frame.
   */
  void OsdCompositor::ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0) return;

    if (enable_timestamp_) {
      struct timeval tv;
      gettimeofday(&tv, nullptr);
      struct tm* tm_info = localtime(&tv.tv_sec);

      char ts_buf[64];
      snprintf(ts_buf, sizeof(ts_buf), "%04d-%02d-%02d %02d:%02d:%02d.%03d",
               tm_info->tm_year + 1900, tm_info->tm_mon + 1, tm_info->tm_mday,
               tm_info->tm_hour, tm_info->tm_min, tm_info->tm_sec,
               static_cast<int>(tv.tv_usec / 1000));

      std::string full_text = text_watermark_.empty() ? std::string(ts_buf) : text_watermark_ + " | " + ts_buf;
      DrawText(abgr_data, width, height, full_text, 16, height - 32);
    } else if (!text_watermark_.empty()) {
      DrawText(abgr_data, width, height, text_watermark_, 16, height - 32);
    }
  }
} // namespace XCamera::Data::Processors::Compositor
