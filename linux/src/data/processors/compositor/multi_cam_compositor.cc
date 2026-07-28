// linux/src/data/processors/compositor/multi_cam_compositor.cc

#include <cstring>
#include <libyuv.h>

#include "multi_cam_compositor.h"

namespace XCamera::Data::Processors::Compositor {
  /**
   * @brief Configures the target arrangement layout.
   *
   * @param layout The layout type (PIP, Side-by-Side, or disabled).
   */
  void MultiCamCompositor::SetLayout(CompositorLayout layout) {
    layout_ = layout;
  }

  /**
   * @brief Updates the secondary camera frame buffer.
   *
   * @param abgr_data Pointer to the raw ABGR frame bytes of the secondary camera.
   * @param width Width of the secondary camera frame.
   * @param height Height of the secondary camera frame.
   */
  void MultiCamCompositor::UpdateSecondaryFrame(const uint8_t* abgr_data, uint32_t width, uint32_t height) {
    if (!abgr_data || width == 0 || height == 0) return;

    size_t frame_bytes = width * height * 4;
    if (secondary_buffer_.size() < frame_bytes) {
      secondary_buffer_.resize(frame_bytes);
    }

    std::memcpy(secondary_buffer_.data(), abgr_data, frame_bytes);
    secondary_w_ = width;
    secondary_h_ = height;
  }

  /**
   * @brief Composites the secondary camera frame onto the primary frame in-place.
   *
   * @param primary_abgr Pointer to the raw ABGR primary camera frame.
   * @param primary_w Width of the primary frame.
   * @param primary_h Height of the primary frame.
   */
  void MultiCamCompositor::ProcessFrame(uint8_t* primary_abgr, uint32_t primary_w, uint32_t primary_h) {
    if (!primary_abgr || primary_w == 0 || primary_h == 0) return;
    if (layout_ == CompositorLayout::kDisabled || secondary_buffer_.empty() || secondary_w_ == 0 || secondary_h_ == 0) return;

    if (layout_ == CompositorLayout::kPictureInPicture) {
      // Inset size: 1/3 of primary dimensions
      uint32_t inset_w = primary_w / 3;
      uint32_t inset_h = primary_h / 3;
      uint32_t start_x = primary_w - inset_w - 16; // 16px right margin
      uint32_t start_y = 16;                       // 16px top margin

      // Scale secondary frame into inset buffer
      std::vector<uint8_t> scaled_inset(inset_w * inset_h * 4);
      libyuv::ARGBScale(
        secondary_buffer_.data(),
        secondary_w_ * 4,
        secondary_w_,
        secondary_h_,
        scaled_inset.data(),
        inset_w * 4,
        inset_w,
        inset_h,
        libyuv::kFilterBilinear
      );

      // Paste inset into primary buffer with border outline
      for (uint32_t y = 0; y < inset_h; ++y) {
        uint32_t py = start_y + y;
        if (py >= primary_h) continue;

        for (uint32_t x = 0; x < inset_w; ++x) {
          uint32_t px = start_x + x;
          if (px >= primary_w) continue;

          size_t primary_idx = (py * primary_w + px) * 4;
          size_t inset_idx = (y * inset_w + x) * 4;

          // Draw white border outline around inset
          if (x == 0 || y == 0 || x == inset_w - 1 || y == inset_h - 1) {
            primary_abgr[primary_idx] = 0xFF;     // B
            primary_abgr[primary_idx + 1] = 0xFF; // G
            primary_abgr[primary_idx + 2] = 0xFF; // R
            primary_abgr[primary_idx + 3] = 0xFF; // A
          } else {
            primary_abgr[primary_idx] = scaled_inset[inset_idx];
            primary_abgr[primary_idx + 1] = scaled_inset[inset_idx + 1];
            primary_abgr[primary_idx + 2] = scaled_inset[inset_idx + 2];
            primary_abgr[primary_idx + 3] = scaled_inset[inset_idx + 3];
          }
        }
      }
    } else if (layout_ == CompositorLayout::kSideBySide) {
      // 50/50 Split view: Left half = Primary scaled, Right half = Secondary scaled
      uint32_t half_w = primary_w / 2;

      std::vector<uint8_t> scaled_right(half_w * primary_h * 4);
      libyuv::ARGBScale(
        secondary_buffer_.data(),
        secondary_w_ * 4,
        secondary_w_,
        secondary_h_,
        scaled_right.data(),
        half_w * 4,
        half_w,
        primary_h,
        libyuv::kFilterBilinear
      );

      for (uint32_t y = 0; y < primary_h; ++y) {
        for (uint32_t x = 0; x < half_w; ++x) {
          size_t primary_dst_idx = (y * primary_w + (half_w + x)) * 4;
          size_t right_src_idx = (y * half_w + x) * 4;

          primary_abgr[primary_dst_idx] = scaled_right[right_src_idx];
          primary_abgr[primary_dst_idx + 1] = scaled_right[right_src_idx + 1];
          primary_abgr[primary_dst_idx + 2] = scaled_right[right_src_idx + 2];
          primary_abgr[primary_dst_idx + 3] = scaled_right[right_src_idx + 3];
        }
      }
    }
  }
} // namespace XCamera::Data::Processors::Compositor
