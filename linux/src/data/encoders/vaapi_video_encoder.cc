// linux/src/data/encoders/vaapi_video_encoder.cc

#include <cstring>
#include <fcntl.h>
#include <glib.h>
#include <libyuv.h>
#include <string>
#include <unistd.h>

#include "vaapi_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Constructs a VaApiVideoEncoder instance.
   *
   * Initializes the encoder state to default values.
   */
  VaApiVideoEncoder::VaApiVideoEncoder()
    : drm_fd_(-1),
      va_display_(nullptr),
      va_config_(VA_INVALID_ID),
      va_context_(VA_INVALID_ID),
      va_surface_(VA_INVALID_ID),
      coded_buf_(VA_INVALID_ID),
      width_(0),
      height_(0),
      bitrate_(0),
      fps_(30),
      frame_index_(0) {}

  /**
   * @brief Destructor.
   *
   * Automatically uninitializes the encoder and releases all resources.
   */
  VaApiVideoEncoder::~VaApiVideoEncoder() {
    Uninitialize();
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
  bool VaApiVideoEncoder::Initialize(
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
    bitrate_ = bitrateBps;
    fps_ = fps;
    frame_index_ = 0;

    // Open first available DRI render node (renderD128-135).
    for (int i = 128; i <= 135; ++i) {
      std::string path = "/dev/dri/renderD" + std::to_string(i);
      drm_fd_ = ::open(path.c_str(), O_RDWR);
      if (drm_fd_ >= 0) {
        g_message("[XCamera] VaApiVideoEncoder: Opened DRI render node %s", path.c_str());
        break;
      }
    }

    // Return error if no DRM device was found.
    if (drm_fd_ < 0) {
      g_message("[XCamera] VaApiVideoEncoder: Failed to open any DRI render node in range D128-135");
      return false;
    }

    // Create VA-API display from DRM file descriptor.
    va_display_ = ::vaGetDisplayDRM(drm_fd_);
    if (!va_display_) {
      g_warning("[XCamera] VaApiVideoEncoder: Failed to get VA display from DRM");
      Uninitialize();
      return false;
    }

    // Initialize VA-API.
    int major_ver, minor_ver;
    VAStatus status = ::vaInitialize(va_display_, &major_ver, &minor_ver);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaInitialize failed: %s", ::vaErrorStr(status));
      Uninitialize();
      return false;
    }

    g_message("[XCamera] VaApiVideoEncoder: VA-API initialized version %d.%d", major_ver, minor_ver);

    // Create encoder configuration and context.
    if (!CreateConfigAndContext()) {
      Uninitialize();
      return false;
    }

    // Allocate NV12 conversion buffer.
    nv12_buffer_.resize(width_ * height_ * 3 / 2);
    return true;
  }

  /**
   * @brief Creates the VA-API encoder configuration and context.
   *
   * This method checks for H.264 encoding support, creates the encoder
   * configuration, allocates surfaces, and sets up the encoding context.
   *
   * @return true if creation succeeded, false otherwise.
   */
  bool VaApiVideoEncoder::CreateConfigAndContext() {
    VAConfigAttrib attrib;
    attrib.type = VAConfigAttribRTFormat;

    VAEntrypoint entrypoint = VAEntrypointEncSlice;
    VAProfile profile = VAProfileH264Main;
    bool found = false;

    // Probe 1: Main Profile, Standard Slice Encode
    VAStatus status = ::vaGetConfigAttributes(va_display_, VAProfileH264Main, VAEntrypointEncSlice, &attrib, 1);
    if (status == VA_STATUS_SUCCESS && (attrib.value & VA_RT_FORMAT_YUV420)) {
      entrypoint = VAEntrypointEncSlice;
      profile = VAProfileH264Main;
      found = true;
    }

    // Probe 2: Main Profile, Low Power Slice Encode (standard on Intel iHD driver)
    if (!found) {
      status = ::vaGetConfigAttributes(va_display_, VAProfileH264Main, VAEntrypointEncSliceLP, &attrib, 1);
      if (status == VA_STATUS_SUCCESS && (attrib.value & VA_RT_FORMAT_YUV420)) {
        entrypoint = VAEntrypointEncSliceLP;
        profile = VAProfileH264Main;
        found = true;
      }
    }

    // Probe 3: High Profile, Standard Slice Encode
    if (!found) {
      status = ::vaGetConfigAttributes(va_display_, VAProfileH264High, VAEntrypointEncSlice, &attrib, 1);
      if (status == VA_STATUS_SUCCESS && (attrib.value & VA_RT_FORMAT_YUV420)) {
        entrypoint = VAEntrypointEncSlice;
        profile = VAProfileH264High;
        found = true;
      }
    }

    // Probe 4: High Profile, Low Power Slice Encode
    if (!found) {
      status = ::vaGetConfigAttributes(va_display_, VAProfileH264High, VAEntrypointEncSliceLP, &attrib, 1);
      if (status == VA_STATUS_SUCCESS && (attrib.value & VA_RT_FORMAT_YUV420)) {
        entrypoint = VAEntrypointEncSliceLP;
        profile = VAProfileH264High;
        found = true;
      }
    }

    // Probe 5: Constrained Baseline Profile, Standard Slice Encode
    if (!found) {
      status = ::vaGetConfigAttributes(va_display_, VAProfileH264ConstrainedBaseline, VAEntrypointEncSlice, &attrib, 1);
      if (status == VA_STATUS_SUCCESS && (attrib.value & VA_RT_FORMAT_YUV420)) {
        entrypoint = VAEntrypointEncSlice;
        profile = VAProfileH264ConstrainedBaseline;
        found = true;
      }
    }

    // Probe 6: Constrained Baseline Profile, Low Power Slice Encode
    if (!found) {
      status = ::vaGetConfigAttributes(va_display_, VAProfileH264ConstrainedBaseline, VAEntrypointEncSliceLP, &attrib, 1);
      if (status == VA_STATUS_SUCCESS && (attrib.value & VA_RT_FORMAT_YUV420)) {
        entrypoint = VAEntrypointEncSliceLP;
        profile = VAProfileH264ConstrainedBaseline;
        found = true;
      }
    }

    if (!found) {
      g_warning("[XCamera] VaApiVideoEncoder: H.264 slice encoding (standard or low-power) not supported by GPU driver.");
      return false;
    }

    // Create encoder configuration.
    status = ::vaCreateConfig(
      va_display_,
      profile,
      entrypoint,
      &attrib,
      1,
      &va_config_
    );
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateConfig failed: %s", ::vaErrorStr(status));
      return false;
    }

    // Allocate input surface.
    status = ::vaCreateSurfaces(
      va_display_,
      VA_RT_FORMAT_YUV420,
      width_,
      height_,
      &va_surface_,
      1,
      nullptr,
      0
    );
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateSurfaces failed: %s", ::vaErrorStr(status));
      return false;
    }

    // Create encoding context.
    status = ::vaCreateContext(
      va_display_,
      va_config_,
      width_,
      height_,
      VA_PROGRESSIVE,
      &va_surface_,
      1,
      &va_context_
    );
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateContext failed: %s", ::vaErrorStr(status));
      return false;
    }

    // Allocate output coded bitstream buffer (H.264 stream packet destination).
    status = ::vaCreateBuffer(
      va_display_,
      va_context_,
      VAEncCodedBufferType,
      width_ * height_ * 1.5,
      1,
      nullptr,
      &coded_buf_
    );
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateBuffer failed: %s", ::vaErrorStr(status));
      return false;
    }

    return true;
  }

  /**
   * @brief Encodes an ABGR frame into H.264 NAL units.
   *
   * This method converts an ABGR frame to NV12 format, uploads it to the
   * VA-API surface, configures encoding parameters, and retrieves the
   * encoded H.264 NAL units.
   *
   * @param abgrData Pointer to the ABGR pixel data.
   * @param outNaluData Output vector to store the encoded NAL units.
   * @param isKeyFrame Output boolean indicating whether the encoded
   *                   frame is a keyframe (I-frame).
   *
   * @return true if encoding succeeded, false otherwise.
   */
  bool VaApiVideoEncoder::EncodeFrame(
    const uint8_t* abgrData,
    std::vector<uint8_t>& outNaluData,
    bool& isKeyFrame
  ) {
    // Validate that the encoder is initialized and input data is valid.
    if (va_context_ == VA_INVALID_ID || !abgrData) return false;

    // Convert ABGR to NV12 format.
    uint8_t* dst_y = nv12_buffer_.data();
    uint8_t* dst_uv = dst_y + (width_ * height_);

    libyuv::ABGRToNV12(
      abgrData, width_ * 4,   // Input ABGR data and stride.
      dst_y, width_,          // Y plane and stride.
      dst_uv, width_,         // UV plane and stride.
      width_, height_         // Frame dimensions.
    );

    // Upload NV12 frame to VA surface via vaCreateImage + vaPutImage.
    VAImageFormat va_image_format;
    va_image_format.fourcc = VA_FOURCC_NV12;
    va_image_format.byte_order = VA_LSB_FIRST;
    va_image_format.bits_per_pixel = 12;

    VAImage image;
    VAStatus status = ::vaCreateImage(va_display_, &va_image_format, width_, height_, &image);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateImage failed: %s", ::vaErrorStr(status));
      return false;
    }

    // Map the image memory for CPU access.
    void* surface_ptr = nullptr;
    status = ::vaMapBuffer(va_display_, image.buf, &surface_ptr);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaMapBuffer failed: %s", ::vaErrorStr(status));
      ::vaDestroyImage(va_display_, image.image_id);
      return false;
    }

    // Copy Y and UV planes to the mapped surface.
    uint8_t* mapped_y = static_cast<uint8_t*>(surface_ptr) + image.offsets[0];
    uint8_t* mapped_uv = static_cast<uint8_t*>(surface_ptr) + image.offsets[1];

    // Copy Y plane.
    for (uint32_t y = 0; y < height_; ++y) {
      std::memcpy(mapped_y + y * image.pitches[0], dst_y + y * width_, width_);
    }

    // Copy UV plane.
    for (uint32_t y = 0; y < height_ / 2; ++y) {
      std::memcpy(mapped_uv + y * image.pitches[1], dst_uv + y * width_, width_);
    }

    // Unmap the image.
    ::vaUnmapBuffer(va_display_, image.buf);

    // Put image to surface.
    status = ::vaPutImage(va_display_, va_surface_, image.image_id, 0, 0, width_, height_, 0, 0, width_, height_);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaPutImage failed: %s", ::vaErrorStr(status));
      ::vaDestroyImage(va_display_, image.image_id);
      return false;
    }

    ::vaDestroyImage(va_display_, image.image_id);

    isKeyFrame = true; // Every frame is a keyframe (I-frame) for single-surface compatibility.

    // Setup sequence parameter buffer.
    VAEncSequenceParameterBufferH264 seq_param;
    std::memset(&seq_param, 0, sizeof(seq_param));
    seq_param.seq_parameter_set_id = 0;
    seq_param.level_idc = 41; // Level 4.1
    seq_param.picture_width_in_mbs = (width_ + 15) / 16;
    seq_param.picture_height_in_mbs = (height_ + 15) / 16;
    seq_param.bits_per_second = bitrate_;
    seq_param.intra_period = 1; // Always I-frame
    seq_param.time_scale = 90000;
    seq_param.num_units_in_tick = 3000; // 30 FPS equivalent

    VABufferID seq_buf;
    status = ::vaCreateBuffer(va_display_, va_context_, VAEncSequenceParameterBufferType, sizeof(seq_param), 1, &seq_param, &seq_buf);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateBuffer seq failed: %s", ::vaErrorStr(status));
      return false;
    }

    // Setup picture parameter buffer.
    VAEncPictureParameterBufferH264 pic_param;
    std::memset(&pic_param, 0, sizeof(pic_param));
    pic_param.seq_parameter_set_id = 0;
    pic_param.pic_parameter_set_id = 0;
    pic_param.last_picture = 0;
    pic_param.CurrPic.picture_id = va_surface_;
    pic_param.CurrPic.frame_idx = frame_index_;
    pic_param.CurrPic.TopFieldOrderCnt = frame_index_ * 2;
    pic_param.CurrPic.BottomFieldOrderCnt = frame_index_ * 2;
    pic_param.CurrPic.flags = 0;
    pic_param.frame_num = frame_index_;
    pic_param.coded_buf = coded_buf_;
    pic_param.pic_fields.bits.entropy_coding_mode_flag = 0; // CAVLC

    // Invalidate reference frames for I-frame only mode.
    for (int i = 0; i < 16; i++) {
      pic_param.ReferenceFrames[i].picture_id = VA_INVALID_SURFACE;
      pic_param.ReferenceFrames[i].flags = VA_PICTURE_H264_INVALID;
    }

    VABufferID pic_buf;
    status = ::vaCreateBuffer(va_display_, va_context_, VAEncPictureParameterBufferType, sizeof(pic_param), 1, &pic_param, &pic_buf);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateBuffer pic failed: %s", ::vaErrorStr(status));
      ::vaDestroyBuffer(va_display_, seq_buf);
      return false;
    }

    // Setup slice parameter buffer.
    VAEncSliceParameterBufferH264 slice_param;
    std::memset(&slice_param, 0, sizeof(slice_param));
    slice_param.slice_type = 2; // I-Slice
    slice_param.num_macroblocks = ((width_ + 15) / 16) * ((height_ + 15) / 16);

    VABufferID slice_buf;
    status = ::vaCreateBuffer(va_display_, va_context_, VAEncSliceParameterBufferType, sizeof(slice_param), 1, &slice_param, &slice_buf);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaCreateBuffer slice failed: %s", ::vaErrorStr(status));
      ::vaDestroyBuffer(va_display_, seq_buf);
      ::vaDestroyBuffer(va_display_, pic_buf);
      return false;
    }

    // Execute GPU encoding commands.
    status = ::vaBeginPicture(va_display_, va_context_, va_surface_);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaBeginPicture failed: %s", ::vaErrorStr(status));
    }

    status = ::vaRenderPicture(va_display_, va_context_, &seq_buf, 1);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaRenderPicture seq failed: %s", ::vaErrorStr(status));
    }

    status = ::vaRenderPicture(va_display_, va_context_, &pic_buf, 1);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaRenderPicture pic failed: %s", ::vaErrorStr(status));
    }

    status = ::vaRenderPicture(va_display_, va_context_, &slice_buf, 1);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaRenderPicture slice failed: %s", ::vaErrorStr(status));
    }

    status = ::vaEndPicture(va_display_, va_context_);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaEndPicture failed: %s", ::vaErrorStr(status));
    }

    // Wait for the encoding to finish.
    status = ::vaSyncSurface(va_display_, va_surface_);
    if (status != VA_STATUS_SUCCESS) {
      g_warning("[XCamera] VaApiVideoEncoder: vaSyncSurface failed: %s", ::vaErrorStr(status));
    }

    // Retrieve the encoded bitstream from coded buffer.
    outNaluData.clear();
    void* coded_ptr = nullptr;
    status = ::vaMapBuffer(va_display_, coded_buf_, &coded_ptr);
    if (status == VA_STATUS_SUCCESS) {
      VACodedBufferSegment* segment = static_cast<VACodedBufferSegment*>(coded_ptr);
      while (segment) {
        if (segment->size > 0 && segment->buf) {
          size_t old_size = outNaluData.size();
          outNaluData.resize(old_size + segment->size);
          std::memcpy(outNaluData.data() + old_size, segment->buf, segment->size);
        }
        segment = static_cast<VACodedBufferSegment*>(segment->next);
      }
      ::vaUnmapBuffer(va_display_, coded_buf_);
    } else {
      g_warning("[XCamera] VaApiVideoEncoder: Failed to map coded buffer: %s", ::vaErrorStr(status));
    }

    // Clean up temporary parameter buffers.
    ::vaDestroyBuffer(va_display_, seq_buf);
    ::vaDestroyBuffer(va_display_, pic_buf);
    ::vaDestroyBuffer(va_display_, slice_buf);

    frame_index_++;
    return !outNaluData.empty();
  }

  /**
   * @brief Finalizes and uninitializes the encoder.
   *
   * This method destroys all VA-API resources, closes the DRM device,
   * and frees internal buffers.
   */
  void VaApiVideoEncoder::Uninitialize() {
    if (va_display_) {
      // Destroy coded buffer.
      if (coded_buf_ != VA_INVALID_ID) {
        ::vaDestroyBuffer(va_display_, coded_buf_);
        coded_buf_ = VA_INVALID_ID;
      }

      // Destroy context.
      if (va_context_ != VA_INVALID_ID) {
        ::vaDestroyContext(va_display_, va_context_);
        va_context_ = VA_INVALID_ID;
      }

      // Destroy surfaces.
      if (va_surface_ != VA_INVALID_ID) {
        ::vaDestroySurfaces(va_display_, &va_surface_, 1);
        va_surface_ = VA_INVALID_ID;
      }

      // Destroy configuration.
      if (va_config_ != VA_INVALID_ID) {
        ::vaDestroyConfig(va_display_, va_config_);
        va_config_ = VA_INVALID_ID;
      }

      // Terminate VA-API display.
      ::vaTerminate(va_display_);
      va_display_ = nullptr;
    }

    // Close DRM device.
    if (drm_fd_ >= 0) {
      ::close(drm_fd_);
      drm_fd_ = -1;
    }

    // Clear the NV12 conversion buffer.
    nv12_buffer_.clear();
  }
} // namespace XCamera::Data::Encoders
