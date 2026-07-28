// linux/src/data/encoders/vaapi_video_encoder.h

#ifndef XCAMERA_DATA_ENCODERS_VAAPI_VIDEO_ENCODER_H_
#define XCAMERA_DATA_ENCODERS_VAAPI_VIDEO_ENCODER_H_

#include <va/va.h>
#include <va/va_drm.h>
#include <vector>

#include "hw_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Hardware video encoder implementation using VA-API (Video Acceleration API).
   *
   * This class provides hardware-accelerated H.264 video encoding using the
   * VA-API framework, which is commonly available on Intel and AMD GPUs.
   *
   * VA-API (Video Acceleration API) is an open-source library that provides
   * hardware-accelerated video encoding and decoding on Linux systems.
   *
   * Key features:
   * - Hardware-accelerated encoding (GPU offload)
   * - Excellent performance for high resolutions (1080p, 4K)
   * - Low CPU usage
   * - Available on Intel integrated GPUs and AMD discrete GPUs
   *
   * Hardware support:
   * - Intel: HD Graphics, Iris Graphics, UHD Graphics (Haswell and newer)
   * - AMD: Radeon GPUs with VCE or UVD (GCN architecture and newer)
   *
   * Requirements:
   * - VA-API drivers installed (intel-media-driver, libva-mesa-driver, etc.)
   * - /dev/dri/renderD* device node
   * - Kernel with DRM/VA-API support
   *
   * Note: The encoder uses NV12 format internally for optimal hardware
   * performance. ABGR input frames are converted to NV12 by the implementation.
   */
  class VaApiVideoEncoder : public HwVideoEncoder {
    public:
      /**
       * @brief Constructs a VaApiVideoEncoder instance.
       *
       * Initializes the encoder state to default values.
       */
      VaApiVideoEncoder();

      /**
       * @brief Destructor.
       *
       * Automatically uninitializes the encoder and releases all resources.
       */
      ~VaApiVideoEncoder() override;

      /**
       * @brief Returns the encoder type.
       *
       * @return HardwareCodecType::VaApi indicating VA-API encoding.
       */
      HardwareCodecType GetType() const override {
        return HardwareCodecType::VaApi;
      }

      /**
       * @brief Initializes the encoder with the given parameters.
       *
       * This method opens the DRM device, initializes the VA-API display,
       * creates the encoder configuration and context, and allocates
       * surface and buffer resources.
       *
       * @param width The frame width in pixels.
       * @param height The frame height in pixels.
       * @param bitrateBps The target bitrate in bits per second.
       * @param fps The target frames per second.
       *
       * @return true if initialization succeeded, false otherwise.
       */
      bool Initialize(
        uint32_t width,
        uint32_t height,
        uint32_t bitrateBps,
        uint32_t fps
      ) override;

      /**
       * @brief Encodes an ABGR frame into H.264 NAL units.
       *
       * This method converts an ABGR frame to NV12 format and submits it
       * to the VA-API encoder. Encoded H.264 NAL units are retrieved from
       * the coded buffer.
       *
       * @param abgrData Pointer to the ABGR pixel data.
       * @param outNaluData Output vector to store the encoded NAL units.
       * @param isKeyFrame Output boolean indicating whether the encoded
       *                   frame is a keyframe (I-frame).
       *
       * @return true if encoding succeeded, false otherwise.
       */
      bool EncodeFrame(
        const uint8_t* abgrData,
        std::vector<uint8_t>& outNaluData,
        bool& isKeyFrame
      ) override;

      /**
       * @brief Finalizes and uninitializes the encoder.
       *
       * This method destroys all VA-API resources, closes the DRM device,
       * and frees internal buffers.
       */
      void Uninitialize() override;

    private:
      /**
       * @brief Creates the VA-API encoder configuration and context.
       *
       * @return true if creation succeeded, false otherwise.
       */
      bool CreateConfigAndContext();

      int drm_fd_;                          ///< DRM device file descriptor.
      VADisplay va_display_;                ///< VA-API display handle.
      VAConfigID va_config_;                ///< VA-API encoder configuration ID.
      VAContextID va_context_;              ///< VA-API encoder context ID.
      VASurfaceID va_surface_;              ///< VA-API surface for input frames.
      VABufferID coded_buf_;                ///< VA-API buffer for encoded output.

      uint32_t width_;                      ///< Frame width in pixels.
      uint32_t height_;                     ///< Frame height in pixels.
      uint32_t bitrate_;                    ///< Target bitrate in bits per second.
      uint32_t fps_;                        ///< Target frames per second.
      uint32_t frame_index_;                ///< Current frame index.
      std::vector<uint8_t> nv12_buffer_;    ///< Buffer for NV12 color conversion.
  };
} // namespace XCamera::Data::Encoders

#endif // XCAMERA_DATA_ENCODERS_VAAPI_VIDEO_ENCODER_H_
