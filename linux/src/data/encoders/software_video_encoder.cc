// linux/src/data/encoders/software_video_encoder.cc

#include <libyuv.h>
#include <cstring>
#include <glib.h>

#include "software_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Constructs a SoftwareVideoEncoder instance.
   *
   * Initializes the encoder state to default values.
   */
  SoftwareVideoEncoder::SoftwareVideoEncoder()
    : encoder_(nullptr),
      width_(0),
      height_(0),
      fps_(30),
      frame_index_(0) {}

  /**
   * @brief Destructor.
   *
   * Automatically uninitializes the encoder and releases all resources.
   */
  SoftwareVideoEncoder::~SoftwareVideoEncoder() {
    Uninitialize();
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
  bool SoftwareVideoEncoder::Initialize(
    uint32_t width,
    uint32_t height,
    uint32_t bitrateBps,
    uint32_t fps
  ) {
    // Uninitialize any existing encoder instance.
    Uninitialize();

    // Store encoder parameters.
    width_ = width;
    height_ = height;
    fps_ = fps;
    frame_index_ = 0;

    // Create the OpenH264 encoder instance.
    if (WelsCreateSVCEncoder(&encoder_) != 0 || encoder_ == nullptr) {
      g_warning("[XCamera] SoftwareVideoEncoder: Failed to create SVC encoder");
      return false;
    }

    SEncParamExt param;
    std::memset(&param, 0, sizeof(SEncParamExt));
    if (encoder_->GetDefaultParams(&param) != 0) {
      g_warning("[XCamera] SoftwareVideoEncoder: Failed to get default parameters");
      WelsDestroySVCEncoder(encoder_);
      encoder_ = nullptr;
      return false;
    }

    param.iUsageType = CAMERA_VIDEO_REAL_TIME;  // Real-time encoding mode.
    param.iRCMode = RC_BITRATE_MODE;            // Constant bitrate mode.
    param.iPicWidth = width_;
    param.iPicHeight = height_;
    param.iTargetBitrate = bitrateBps;          // Target bitrate in bps.
    param.fMaxFrameRate = static_cast<float>(fps_);  // Maximum framerate.

    // Configure single spatial layer parameters
    param.iSpatialLayerNum = 1;
    param.sSpatialLayers[0].iVideoWidth = width_;
    param.sSpatialLayers[0].iVideoHeight = height_;
    param.sSpatialLayers[0].fFrameRate = static_cast<float>(fps_);
    param.sSpatialLayers[0].iSpatialBitrate = bitrateBps;
    param.sSpatialLayers[0].uiProfileIdc = PRO_BASELINE; // Baseline profile

    // Initialize the encoder with the configured parameters.
    if (encoder_->InitializeExt(&param) != 0) {
      g_warning("[XCamera] SoftwareVideoEncoder: Failed to initialize SVC encoder");
      WelsDestroySVCEncoder(encoder_);
      encoder_ = nullptr;
      return false;
    }

    // Allocate YUV420P buffer: Y size = width * height, U and V size = (width * height) / 4.
    // The total size is 1.5 times the pixel count.
    yuv_buffer_.resize(width_ * height_ * 3 / 2);
    return true;
  }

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
  bool SoftwareVideoEncoder::EncodeFrame(
    const uint8_t* abgrData,
    std::vector<uint8_t>& outNaluData,
    bool& isKeyFrame
  ) {
    // Validate that the encoder is initialized and input data is valid.
    if (!encoder_ || !abgrData) return false;

    // Convert ABGR to YUV420P (I420) format.
    // YUV420 uses three planes: Y (luma) and U/V (chroma).
    uint8_t* dst_y = yuv_buffer_.data();
    uint8_t* dst_u = dst_y + (width_ * height_);
    uint8_t* dst_v = dst_u + (width_ * height_ / 4);

    // Use libyuv for fast color space conversion.
    libyuv::ABGRToI420(
      abgrData, width_ * 4,       // Input ABGR data and stride.
      dst_y, width_,              // Y plane and stride.
      dst_u, width_ / 2,          // U plane and stride.
      dst_v, width_ / 2,          // V plane and stride.
      width_, height_             // Frame dimensions.
    );

    // Prepare the source picture structure for the encoder.
    SSourcePicture pic;
    std::memset(&pic, 0, sizeof(SSourcePicture));
    pic.iPicWidth = width_;
    pic.iPicHeight = height_;
    pic.iColorFormat = videoFormatI420;  // YUV420 color format.
    pic.iStride[0] = width_;
    pic.iStride[1] = width_ / 2;
    pic.iStride[2] = width_ / 2;
    pic.pData[0] = dst_y;
    pic.pData[1] = dst_u;
    pic.pData[2] = dst_v;
    pic.uiTimeStamp = (frame_index_ * 1000) / fps_;  // Timestamp in milliseconds.

    // Encode the frame.
    SFrameBSInfo info;
    std::memset(&info, 0, sizeof(SFrameBSInfo));

    int encode_res = encoder_->EncodeFrame(&pic, &info);
    if (encode_res != 0) {
      g_warning("[XCamera] SoftwareVideoEncoder: EncodeFrame failed: res=%d", encode_res);
      return false;
    }

    // Increment frame index after successful encoding.
    frame_index_++;

    // Determine if this frame is a keyframe (IDR frame).
    isKeyFrame = (info.eFrameType == videoFrameTypeIDR);

    // Extract the encoded NAL units from the encoder output.
    outNaluData.clear();
    for (int i = 0; i < info.iLayerNum; ++i) {
      SLayerBSInfo* layer = &info.sLayerInfo[i];
      int layer_size = 0;
      for (int j = 0; j < layer->iNalCount; ++j) {
        layer_size += layer->pNalLengthInByte[j];
      }
      size_t old_size = outNaluData.size();
      outNaluData.resize(old_size + layer_size);
      std::memcpy(outNaluData.data() + old_size, layer->pBsBuf, layer_size);
    }

    return !outNaluData.empty();
  }

  /**
   * @brief Finalizes and uninitializes the encoder.
   *
   * This method releases all OpenH264 resources and frees internal buffers.
   */
  void SoftwareVideoEncoder::Uninitialize() {
    // Destroy the encoder if it exists.
    if (encoder_) {
      encoder_->Uninitialize();
      WelsDestroySVCEncoder(encoder_);
      encoder_ = nullptr;
    }

    // Clear the YUV conversion buffer.
    yuv_buffer_.clear();
  }
} // namespace XCamera::Data::Encoders
