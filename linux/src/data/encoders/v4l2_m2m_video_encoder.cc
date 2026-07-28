// linux/src/data/encoders/v4l2_m2m_video_encoder.cc

#include <cstring>
#include <fcntl.h>
#include <glib.h>
#include <libyuv.h>
#include <linux/videodev2.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>

#include "v4l2_m2m_video_encoder.h"

namespace XCamera::Data::Encoders {
  /**
   * @brief Constructs a V4L2M2MVideoEncoder instance.
   *
   * Initializes the encoder state to default values.
   */
  V4L2M2MVideoEncoder::V4L2M2MVideoEncoder()
    : fd_(-1),
      width_(0),
      height_(0),
      fps_(30),
      frame_index_(0) {}

  /**
   * @brief Destructor.
   *
   * Automatically uninitializes the encoder and releases all resources.
   */
  V4L2M2MVideoEncoder::~V4L2M2MVideoEncoder() {
    Uninitialize();
  }

  /**
   * @brief Initializes the encoder with the given parameters.
   *
   * This method probes for a V4L2 M2M encoder device, opens it, configures
   * the input and output queues, and starts streaming.
   *
   * @param width The frame width in pixels.
   * @param height The frame height in pixels.
   * @param bitrateBps The target bitrate in bits per second.
   * @param fps The target frames per second.
   *
   * @return true if initialization succeeded, false otherwise.
   */
  bool V4L2M2MVideoEncoder::Initialize(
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

    // Find and open a valid V4L2 M2M encoder device.
    for (int i = 10; i <= 20; ++i) {
      std::string path = "/dev/video" + std::to_string(i);
      int temp_fd = ::open(path.c_str(), O_RDWR | O_NONBLOCK);
      if (temp_fd >= 0) {
        struct v4l2_capability cap;
        if (::ioctl(temp_fd, VIDIOC_QUERYCAP, &cap) == 0) {
          // Check if the device supports memory-to-memory operations.
          if (cap.capabilities & V4L2_CAP_VIDEO_M2M) {
            fd_ = temp_fd;
            device_path_ = path;
            break;
          }
        }
        ::close(temp_fd);
      }
    }

    // Return error if no suitable device was found.
    if (fd_ < 0) {
      g_message("[XCamera] V4L2M2MVideoEncoder: No V4L2 M2M encoder device found on this system");
      return false;
    }

    g_message("[XCamera] V4L2M2MVideoEncoder: Opened M2M encoder at %s", device_path_.c_str());

    // Step 1: Set OUTPUT format (raw frames input to encoder).
    struct v4l2_format fmt;
    std::memset(&fmt, 0, sizeof(fmt));
    fmt.type = V4L2_BUF_TYPE_VIDEO_OUTPUT;
    fmt.fmt.pix.width = width_;
    fmt.fmt.pix.height = height_;
    fmt.fmt.pix.pixelformat = V4L2_PIX_FMT_YUV420; // YUV420 format.
    fmt.fmt.pix.field = V4L2_FIELD_NONE;

    if (::ioctl(fd_, VIDIOC_S_FMT, &fmt) < 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to set OUTPUT format");
      Uninitialize();
      return false;
    }

    // Step 2: Set CAPTURE format (compressed H.264 stream output from encoder).
    std::memset(&fmt, 0, sizeof(fmt));
    fmt.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
    fmt.fmt.pix.width = width_;
    fmt.fmt.pix.height = height_;
    fmt.fmt.pix.pixelformat = V4L2_PIX_FMT_H264;
    fmt.fmt.pix.field = V4L2_FIELD_NONE;

    if (::ioctl(fd_, VIDIOC_S_FMT, &fmt) < 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to set CAPTURE format");
      Uninitialize();
      return false;
    }

    // Set bitrate control parameter if supported.
    struct v4l2_control ctrl;
    std::memset(&ctrl, 0, sizeof(ctrl));
    ctrl.id = V4L2_CID_MPEG_VIDEO_BITRATE;
    ctrl.value = bitrateBps;
    ::ioctl(fd_, VIDIOC_S_CTRL, &ctrl);

    // Setup and memory-map queues.
    if (!SetupQueue(V4L2_BUF_TYPE_VIDEO_OUTPUT, V4L2_PIX_FMT_YUV420, 2) ||
        !SetupQueue(V4L2_BUF_TYPE_VIDEO_CAPTURE, V4L2_PIX_FMT_H264, 2)) {
      Uninitialize();
      return false;
    }

    // Start streaming on both queues.
    uint32_t type = V4L2_BUF_TYPE_VIDEO_OUTPUT;
    if (::ioctl(fd_, VIDIOC_STREAMON, &type) < 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to start OUTPUT stream");
      Uninitialize();
      return false;
    }

    type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
    if (::ioctl(fd_, VIDIOC_STREAMON, &type) < 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to start CAPTURE stream");
      Uninitialize();
      return false;
    }

    // Pre-enqueue all empty CAPTURE buffers so the hardware has buffers to write encoded frames to.
    for (size_t i = 0; i < capture_buffers_.size(); ++i) {
      struct v4l2_buffer buf;
      std::memset(&buf, 0, sizeof(buf));
      buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
      buf.memory = V4L2_MEMORY_MMAP;
      buf.index = i;
      if (::ioctl(fd_, VIDIOC_QBUF, &buf) < 0) {
        g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to pre-enqueue CAPTURE buffer");
      }
    }

    // Allocate YUV420P buffer: Y size = width * height, U and V size = (width * height) / 4.
    yuv_buffer_.resize(width_ * height_ * 3 / 2);
    return true;
  }

  /**
   * @brief Sets up a V4L2 queue with the specified parameters.
   *
   * This method requests buffers, queries them, and maps them into memory.
   *
   * @param type The V4L2 buffer type (V4L2_BUF_TYPE_VIDEO_OUTPUT or
   *             V4L2_BUF_TYPE_VIDEO_CAPTURE).
   * @param format The FourCC pixel format code.
   * @param num_buffers The number of buffers to allocate.
   *
   * @return true if the queue was successfully setup, false otherwise.
   */
  bool V4L2M2MVideoEncoder::SetupQueue(uint32_t type, uint32_t format, uint32_t num_buffers) {
    // Request buffers from the V4L2 device.
    struct v4l2_requestbuffers req;
    std::memset(&req, 0, sizeof(req));
    req.count = num_buffers;
    req.type = type;
    req.memory = V4L2_MEMORY_MMAP;

    if (::ioctl(fd_, VIDIOC_REQBUFS, &req) < 0 || req.count == 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: REQBUFS failed for type %u", type);
      return false;
    }

    // Get reference to the appropriate buffer vector.
    auto& buffers = (type == V4L2_BUF_TYPE_VIDEO_OUTPUT) ? output_buffers_ : capture_buffers_;
    buffers.resize(req.count);

    // Query and map each buffer.
    for (uint32_t i = 0; i < req.count; ++i) {
      struct v4l2_buffer buf;
      std::memset(&buf, 0, sizeof(buf));
      buf.type = type;
      buf.memory = V4L2_MEMORY_MMAP;
      buf.index = i;

      if (::ioctl(fd_, VIDIOC_QUERYBUF, &buf) < 0) {
        g_warning("[XCamera] V4L2M2MVideoEncoder: QUERYBUF failed for buffer %u", i);
        return false;
      }

      // Memory-map the buffer.
      buffers[i].length = buf.length;
      buffers[i].start = ::mmap(
        nullptr,
        buf.length,
        PROT_READ | PROT_WRITE,
        MAP_SHARED,
        fd_,
        buf.m.offset
      );

      if (buffers[i].start == MAP_FAILED) {
        g_warning("[XCamera] V4L2M2MVideoEncoder: mmap failed for buffer %u", i);
        return false;
      }
    }

    return true;
  }

  /**
   * @brief Encodes an ABGR frame into H.264 NAL units.
   *
   * This method converts an ABGR frame to YUV420 format, submits it to the
   * V4L2 M2M encoder via the OUTPUT queue, and retrieves the encoded
   * H.264 NAL units from the CAPTURE queue.
   *
   * @param abgrData Pointer to the ABGR pixel data.
   * @param outNaluData Output vector to store the encoded NAL units.
   * @param isKeyFrame Output boolean indicating whether the encoded
   *                   frame is a keyframe (I-frame).
   *
   * @return true if encoding succeeded, false otherwise.
   */
  bool V4L2M2MVideoEncoder::EncodeFrame(
      const uint8_t* abgrData,
      std::vector<uint8_t>& outNaluData,
      bool& isKeyFrame) {
    // Validate that the encoder is initialized and input data is valid.
    if (fd_ < 0 || !abgrData) return false;

    // Convert ABGR to YUV420P (I420) format.
    // YUV420 uses three planes: Y (luma) and U/V (chroma).
    libyuv::ABGRToI420(
      abgrData, width_ * 4,                                         // Input ABGR data and stride.
      yuv_buffer_.data(), width_,                                   // Y plane and stride.
      yuv_buffer_.data() + (width_ * height_), width_ / 2,          // U plane and stride.
      yuv_buffer_.data() + (width_ * height_ * 5 / 4), width_ / 2,  // V plane and stride.
      width_, height_                                               // Frame dimensions.
    );

    // Step 1: Enqueue raw YUV buffer to OUTPUT queue.
    struct v4l2_buffer out_buf;
    std::memset(&out_buf, 0, sizeof(out_buf));
    out_buf.type = V4L2_BUF_TYPE_VIDEO_OUTPUT;
    out_buf.memory = V4L2_MEMORY_MMAP;

    // Dequeue an available output buffer.
    if (::ioctl(fd_, VIDIOC_DQBUF, &out_buf) < 0) {
      // If none are dequeued, fallback to index 0.
      out_buf.index = 0;
    }

    // Copy the YUV data to the output buffer.
    std::memcpy(output_buffers_[out_buf.index].start, yuv_buffer_.data(), yuv_buffer_.size());
    out_buf.bytesused = yuv_buffer_.size();

    // Queue the buffer to the device.
    if (::ioctl(fd_, VIDIOC_QBUF, &out_buf) < 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to enqueue OUTPUT buffer");
      return false;
    }

    // Step 2: Dequeue encoded H.264 buffer from CAPTURE queue.
    struct v4l2_buffer cap_buf;
    std::memset(&cap_buf, 0, sizeof(cap_buf));
    cap_buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
    cap_buf.memory = V4L2_MEMORY_MMAP;

    // Wait for the encoded frame with retries (non-blocking).
    int ret = -1;
    for (int retry = 0; retry < 5; ++retry) {
      ret = ::ioctl(fd_, VIDIOC_DQBUF, &cap_buf);
      if (ret == 0) break;
      ::usleep(2000); // 2ms sleep to let hardware encoder process.
    }

    // If no encoded frame is ready yet, return empty (async processing).
    if (ret < 0) {
      outNaluData.clear();
      return true;
    }

    // Copy the encoded data to the output vector.
    outNaluData.resize(cap_buf.bytesused);
    std::memcpy(outNaluData.data(), capture_buffers_[cap_buf.index].start, cap_buf.bytesused);

    // Check if this frame is a keyframe (I-frame).
    isKeyFrame = (cap_buf.flags & V4L2_BUF_FLAG_KEYFRAME);

    // Re-enqueue the capture buffer to the device.
    if (::ioctl(fd_, VIDIOC_QBUF, &cap_buf) < 0) {
      g_warning("[XCamera] V4L2M2MVideoEncoder: Failed to re-enqueue CAPTURE buffer");
    }

    frame_index_++;
    return true;
  }

  /**
   * @brief Frees all buffers for a V4L2 queue.
   *
   * @param type The V4L2 buffer type to free.
   */
  void V4L2M2MVideoEncoder::FreeQueue(uint32_t type) {
    // Get reference to the appropriate buffer vector.
    auto& buffers = (type == V4L2_BUF_TYPE_VIDEO_OUTPUT) ? output_buffers_ : capture_buffers_;

    // Unmap all buffers.
    for (auto& buf : buffers) {
      if (buf.start && buf.start != MAP_FAILED) {
        ::munmap(buf.start, buf.length);
      }
    }
    buffers.clear();
  }

  /**
   * @brief Finalizes and uninitializes the encoder.
   *
   * This method stops streaming, frees all buffers, closes the device,
   * and clears internal buffers.
   */
  void V4L2M2MVideoEncoder::Uninitialize() {
    if (fd_ >= 0) {
      // Stop streaming on both queues.
      uint32_t type = V4L2_BUF_TYPE_VIDEO_OUTPUT;
      ::ioctl(fd_, VIDIOC_STREAMOFF, &type);
      type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
      ::ioctl(fd_, VIDIOC_STREAMOFF, &type);

      // Free all buffers.
      FreeQueue(V4L2_BUF_TYPE_VIDEO_OUTPUT);
      FreeQueue(V4L2_BUF_TYPE_VIDEO_CAPTURE);

      // Close the device file descriptor.
      ::close(fd_);
      fd_ = -1;
    }

    // Clear the YUV conversion buffer.
    yuv_buffer_.clear();
  }
} // namespace XCamera::Data::Encoders
