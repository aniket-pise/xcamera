// linux/src/data/encoders/hw_video_encoder.h

#ifndef XCAMERA_DATA_ENCODERS_HW_VIDEO_ENCODER_H_
#define XCAMERA_DATA_ENCODERS_HW_VIDEO_ENCODER_H_

#include <cstdint>
#include <vector>

namespace XCamera::Data::Encoders {
  /**
   * @brief Supported hardware codec types for video encoding.
   *
   * This enum defines the available encoding backends that the system
   * may support, ordered by preference for hardware acceleration.
   */
  enum class HardwareCodecType {
    /**
     * @brief Intel / AMD VA-API (Video Acceleration API).
     *
     * Available via /dev/dri/renderD* devices. Commonly found on
     * Intel integrated GPUs and AMD discrete GPUs. Provides efficient
     * hardware-accelerated H.264/H.265 encoding.
     */
    VaApi,

    /**
     * @brief NVIDIA NVENC (NVIDIA Encoder).
     *
     * NVIDIA's hardware encoder available on GeForce and Quadro GPUs.
     * Provides high-performance H.264/H.265 encoding with low latency.
     */
    NvEnc,

    /**
     * @brief ARM V4L2 Memory-to-Memory encoder.
     *
     * Available on ARM platforms (Raspberry Pi, Rockchip, i.MX, etc.)
     * via /dev/video-enc nodes. Provides hardware-accelerated encoding
     * on embedded devices.
     */
    V4L2M2M,

    /**
     * @brief Software encoder fallback (OpenH264).
     *
     * Software-based encoding using OpenH264 library. Provides maximum
     * compatibility but uses CPU resources. Suitable as a fallback when
     * no hardware encoders are available.
     */
    Software
  };

  /**
   * @brief Abstract interface for video encoders (Hardware-accelerated or Software).
   *
   * This interface defines the contract for video encoding operations,
   * supporting both hardware-accelerated backends (VA-API, NVENC, V4L2 M2M)
   * and software encoding (OpenH264) as a fallback.
   *
   * The encoder lifecycle consists of:
   * 1. Initialize() - Setup with resolution, bitrate, and framerate
   * 2. EncodeFrame() - Encode individual frames repeatedly
   * 3. Uninitialize() - Clean up resources
   *
   * Implementations should be thread-safe and handle the specific
   * requirements of each backend.
   */
  class HwVideoEncoder {
    public:
      virtual ~HwVideoEncoder() = default;

      /**
       * @brief Returns the active codec backend type.
       *
       * @return The HardwareCodecType currently being used by this encoder instance.
       */
      virtual HardwareCodecType GetType() const = 0;

      /**
       * @brief Initializes the encoder with the given parameters.
       *
       * This method sets up the encoder with the specified resolution,
       * target bitrate, and framerate.
       *
       * @param width The frame width in pixels.
       * @param height The frame height in pixels.
       * @param bitrateBps The target bitrate in bits per second.
       * @param fps The target frames per second.
       *
       * @return true if initialization succeeded, false otherwise.
       *
       * @throws EncoderException if initialization fails due to
       *         unsupported parameters or resource allocation errors.
       */
      virtual bool Initialize(
        uint32_t width,
        uint32_t height,
        uint32_t bitrateBps,
        uint32_t fps
      ) = 0;

      /**
       * @brief Encodes an ABGR frame into H.264 NAL units.
       *
       * This method takes a raw ABGR frame and encodes it into
       * H.264 NAL units for storage or streaming.
       *
       * @param abgrData Pointer to the ABGR pixel data. Must contain
       *                 width * height * 4 bytes.
       * @param outNaluData Output vector to store the encoded NAL units.
       * @param isKeyFrame Output boolean indicating whether the encoded
       *                   frame is a key frame (I-frame).
       *
       * @return true if encoding succeeded, false otherwise.
       *
       * @throws EncoderException if encoding fails due to invalid data
       *         or encoder errors.
       */
      virtual bool EncodeFrame(
        const uint8_t* abgrData,
        std::vector<uint8_t>& outNaluData,
        bool& isKeyFrame
      ) = 0;

      /**
       * @brief Finalizes and uninitializes the encoder.
       *
       * This method releases all resources associated with the encoder,
       * including internal buffers and hardware contexts. The encoder
       * can be reinitialized with Initialize() after calling this method.
       */
      virtual void Uninitialize() = 0;

      /**
       * @brief Detects the best available hardware encoder on the host system.
       *
       * This static method probes the system for supported hardware encoding
       * interfaces in order of preference: VA-API, V4L2 M2M, and software
       * fallback.
       *
       * @return The detected HardwareCodecType:
       *         - VaApi if VA-API render node is available
       *         - V4L2M2M if a V4L2 memory-to-memory encoder is found
       *         - Software if no hardware encoder is detected
       */
      static HardwareCodecType DetectBestAvailableEncoder();
  };
} // namespace XCamera::Data::Encoders

#endif // XCAMERA_DATA_ENCODERS_HW_VIDEO_ENCODER_H_
