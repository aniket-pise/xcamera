// linux/src/data/processors/compositor/multi_cam_compositor.h

#ifndef XCAMERA_DATA_PROCESSORS_MULTI_CAM_COMPOSITOR_H_
#define XCAMERA_DATA_PROCESSORS_MULTI_CAM_COMPOSITOR_H_

#include <cstdint>
#include <vector>

namespace XCamera::Data::Processors::Compositor {
  /**
   * @brief Multi-camera arrangement layouts.
   */
  enum class CompositorLayout {
    kDisabled,          ///< Single camera layout.
    kPictureInPicture,  ///< Secondary camera inset in top-right corner.
    kSideBySide         ///< 50/50 split view layout.
  };

  /**
   * @brief High-performance multi-camera compositor.
   *
   * Coordinates the blending and scaling of two separate camera feeds (primary and secondary)
   * into a unified output buffer using libyuv scaling algorithms.
   */
  class MultiCamCompositor {
    public:
      /**
       * @brief Default constructor.
       */
      MultiCamCompositor() = default;

      /**
       * @brief Default destructor.
       */
      ~MultiCamCompositor() = default;

      /**
       * @brief Configures the target arrangement layout.
       *
       * @param layout The layout type (PIP, Side-by-Side, or disabled).
       */
      void SetLayout(CompositorLayout layout);
      
      /**
       * @brief Updates the secondary camera frame buffer.
       *
       * @param abgr_data Pointer to the raw ABGR frame bytes of the secondary camera.
       * @param width Width of the secondary camera frame.
       * @param height Height of the secondary camera frame.
       */
      void UpdateSecondaryFrame(const uint8_t* abgr_data, uint32_t width, uint32_t height);

      /**
       * @brief Composites the secondary camera frame onto the primary frame in-place.
       *
       * @param primary_abgr_data Pointer to the raw ABGR primary camera frame.
       * @param primary_w Width of the primary frame.
       * @param primary_h Height of the primary frame.
       */
      void ProcessFrame(uint8_t* primary_abgr_data, uint32_t primary_w, uint32_t primary_h);

    private:
      CompositorLayout layout_{CompositorLayout::kDisabled};  ///< Current compositor arrangement layout.
      std::vector<uint8_t> secondary_buffer_;                 ///< Cached buffer holding the secondary frame data.
      uint32_t secondary_w_{0};                               ///< Width of the cached secondary frame.
      uint32_t secondary_h_{0};                               ///< Height of the cached secondary frame.
  };
} // namespace XCamera::Data::Processors::Compositor

#endif // XCAMERA_DATA_PROCESSORS_MULTI_CAM_COMPOSITOR_H_
