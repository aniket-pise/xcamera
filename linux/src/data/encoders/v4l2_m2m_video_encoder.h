// linux/src/data/encoders/v4l2_m2m_video_encoder.h

#ifndef XCAMERA_DATA_ENCODERS_V4L2_M2M_VIDEO_ENCODER_H_
#define XCAMERA_DATA_ENCODERS_V4L2_M2M_VIDEO_ENCODER_H_

#include <string>
#include <vector>

#include "hw_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Hardware video encoder implementation using V4L2 Memory-to-Memory (M2M).
   *
   * This class provides hardware-accelerated H.264 video encoding using
   * the V4L2 M2M (Memory-to-Memory) framework. It is commonly available on
   * ARM platforms such as Raspberry Pi, Rockchip, i.MX, and other embedded
   * systems that provide hardware video encoding blocks.
   *
   * V4L2 M2M works by processing buffers through two queues:
   * - OUTPUT queue: Input frames (raw YUV data) submitted to the encoder
   * - CAPTURE queue: Output frames (encoded H.264 NAL units) retrieved from the encoder
   *
   * Key features:
   * - Hardware-accelerated encoding (CPU offload)
   * - Lower power consumption compared to software encoding
   * - Real-time performance for high resolutions
   * - Limited to specific hardware platforms
   *
   * Hardware support:
   * - Raspberry Pi (VideoCore GPU)
   * - Rockchip (RK3288, RK3399, etc.)
   * - NXP i.MX series
   * - Allwinner and other ARM SoCs
   *
   * Note: Availability depends on kernel support and device tree configuration.
   */
  class V4L2M2MVideoEncoder : public HwVideoEncoder {
    public:
      /**
       * @brief Constructs a V4L2M2MVideoEncoder instance.
       *
       * Initializes the encoder state to default values.
       */
      V4L2M2MVideoEncoder();

      /**
       * @brief Destructor.
       *
       * Automatically uninitializes the encoder and releases all resources.
       */
      ~V4L2M2MVideoEncoder() override;

      /**
       * @brief Returns the encoder type.
       *
       * @return HardwareCodecType::V4L2M2M indicating V4L2 M2M encoding.
       */
      HardwareCodecType GetType() const override {
        return HardwareCodecType::V4L2M2M;
      }

      /**
       * @brief Initializes the encoder with the given parameters.
       *
       * This method opens the V4L2 M2M device, configures the input and output
       * queues, and prepares the encoder for operation.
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
       * This method converts an ABGR frame to YUV420 format and submits it
       * to the V4L2 M2M encoder via the OUTPUT queue. Encoded NAL units are
       * retrieved from the CAPTURE queue.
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
       * This method stops the encoder, releases all V4L2 buffers, closes
       * the device file descriptor, and frees internal resources.
       */
      void Uninitialize() override;

    private:
      /**
       * @brief Represents a V4L2 memory buffer.
       */
      struct M2MBuffer {
        void* start;     ///< Pointer to the buffer data.
        size_t length;   ///< Length of the buffer in bytes.
      };

      /**
       * @brief Sets up a V4L2 queue with the specified parameters.
       *
       * @param type The V4L2 buffer type (V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE or
       *             V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE).
       * @param format The FourCC pixel format code.
       * @param num_buffers The number of buffers to allocate.
       *
       * @return true if the queue was successfully setup, false otherwise.
       */
      bool SetupQueue(uint32_t type, uint32_t format, uint32_t num_buffers);

      /**
       * @brief Frees all buffers for a V4L2 queue.
       *
       * @param type The V4L2 buffer type to free.
       */
      void FreeQueue(uint32_t type);

      int fd_;                                     ///< V4L2 device file descriptor.
      uint32_t width_;                             ///< Frame width in pixels.
      uint32_t height_;                            ///< Frame height in pixels.
      uint32_t fps_;                               ///< Target frames per second.
      uint32_t frame_index_;                       ///< Current frame index.
      std::string device_path_;                    ///< V4L2 M2M device path (e.g., "/dev/video11").

      std::vector<M2MBuffer> output_buffers_;      ///< Encoder input buffers (OUTPUT queue).
      std::vector<M2MBuffer> capture_buffers_;     ///< Encoder output buffers (CAPTURE queue).
      std::vector<uint8_t> yuv_buffer_;            ///< Buffer for YUV420 color conversion.
  };
} // namespace XCamera::Data::Encoders

#endif // XCAMERA_DATA_ENCODERS_V4L2_M2M_VIDEO_ENCODER_H_
