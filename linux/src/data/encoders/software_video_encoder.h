// linux/src/data/encoders/software_video_encoder.h

#ifndef XCAMERA_DATA_ENCODERS_SOFTWARE_VIDEO_ENCODER_H_
#define XCAMERA_DATA_ENCODERS_SOFTWARE_VIDEO_ENCODER_H_

#include <wels/codec_api.h>

#include "hw_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Software video encoder implementation using OpenH264.
   *
   * This class provides a software-based H.264 video encoder using the
   * OpenH264 library. It serves as a fallback when hardware encoding is
   * not available, ensuring compatibility across all platforms.
   *
   * OpenH264 is an open-source H.264 encoder from Cisco Systems that
   * provides good quality encoding with configurable bitrate and
   * performance settings.
   *
   * Key features:
   * - CPU-based encoding (no hardware acceleration required)
   * - Configurable bitrate and framerate
   * - I-frame (keyframe) and P-frame generation
   * - RGBA to YUV420 conversion
   *
   * Performance considerations:
   * - Software encoding is CPU-intensive and may impact system performance
   * - Suitable for lower resolutions and framerates
   * - Consider using hardware encoders (VA-API, NVENC, V4L2 M2M) when available
   */
  class SoftwareVideoEncoder : public HwVideoEncoder {
    public:
      /**
       * @brief Constructs a SoftwareVideoEncoder instance.
       *
       * Initializes the encoder state to default values.
       */
      SoftwareVideoEncoder();

      /**
       * @brief Destructor.
       *
       * Automatically uninitializes the encoder and releases all resources.
       */
      ~SoftwareVideoEncoder() override;

      /**
       * @brief Returns the encoder type.
       *
       * @return HardwareCodecType::Software indicating software encoding.
       */
      HardwareCodecType GetType() const override {
        return HardwareCodecType::Software;
      }

      /**
       * @brief Initializes the encoder with the given parameters.
       *
       * This method sets up the OpenH264 encoder with the specified
       * resolution, bitrate, and framerate.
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
       * This method converts an ABGR frame to YUV420 format and encodes
       * it using the OpenH264 library.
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
       * This method releases all OpenH264 resources and frees internal buffers.
       */
      void Uninitialize() override;

    private:
      ISVCEncoder* encoder_;            ///< OpenH264 encoder context.
      uint32_t width_;                  ///< Frame width in pixels.
      uint32_t height_;                 ///< Frame height in pixels.
      uint32_t fps_;                    ///< Target frames per second.
      uint32_t frame_index_;            ///< Current frame index (for keyframe interval).
      std::vector<uint8_t> yuv_buffer_; ///< Buffer for YUV420 conversion.
  };
} // namespace XCamera::Data::Encoders

#endif // XCAMERA_DATA_ENCODERS_SOFTWARE_VIDEO_ENCODER_H_
