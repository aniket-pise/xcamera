// linux/src/data/drivers/pipewire/pipewire_driver.cc

#include <gio/gio.h>
#include <glib.h>
#include <spa/param/video/format.h>
#include <spa/pod/builder.h>

#include "pipewire_driver.h"

namespace XCamera::Data::Drivers::Pipewire {
  /**
   * @brief Constructs a PipewireDriver instance.
   *
   * Initializes the Pipewire library. This must be called before any
   * other Pipewire operations.
   */
  PipewireDriver::PipewireDriver() {
    pw_init(nullptr, nullptr);
  }

  /**
   * @brief Destructor.
   *
   * Stops the stream and cleans up all Pipewire resources including
   * the thread loop, context, and stream. Also deinitializes the
   * Pipewire library.
   */
  PipewireDriver::~PipewireDriver() {
    StopStream();
    pw_deinit();
  }

  /**
   * @brief Initializes the Pipewire driver and establishes a connection.
   *
   * This method sets up the necessary infrastructure for Pipewire
   * communication. It connects to the session bus for Portal camera
   * interactions.
   *
   * @return true if initialization succeeded, false otherwise.
   */
  bool PipewireDriver::Initialize() {
    // Connect to the Desktop Portal to get the camera PipeWire FD.
    // Note: We use GDBus (part of GLib/GIO) to communicate with
    // org.freedesktop.portal.Camera.
    GError* error = nullptr;
    GDBusConnection* connection = g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &error);
    if (!connection) {
      g_warning("[XCamera] Failed to connect to session bus: %s", error->message);
      g_error_free(error);
      return false;
    }

    // Return true since GDBus connection is available for Portal camera interactions.
    return true;
  }

  /**
   * @brief Pipewire stream event callbacks.
   *
   * This structure defines the callbacks that will be invoked by Pipewire
   * for stream events such as parameter changes and frame processing.
   */
  static const struct pw_stream_events stream_events = {
    .version = PW_VERSION_STREAM_EVENTS,
    .destroy = nullptr,
    .state_changed = nullptr,
    .control_info = nullptr,
    .param_changed = PipewireDriver::OnStreamParamChanged,
    .process = PipewireDriver::OnStreamProcess
  };

  /**
   * @brief Starts the video capture stream.
   *
   * This method creates a Pipewire stream, configures it with the
   * appropriate video format (RGB), and begins capturing frames.
   *
   * @param callback Function called for each captured frame.
   *
   * @return true if streaming started successfully, false otherwise.
   */
  bool PipewireDriver::StartStream(std::function<void(const PipewireFrame&)> callback) {
    // Return early if already streaming.
    if (is_streaming_) return true;

    // Store the user callback.
    callback_ = callback;

    // Create a thread loop for async processing.
    thread_loop_ = pw_thread_loop_new("xcamera-pipewire", nullptr);
    if (!thread_loop_) return false;

    // Create a Pipewire context.
    context_ = pw_context_new(pw_thread_loop_get_loop(thread_loop_), nullptr, 0);
    if (!context_) {
      pw_thread_loop_destroy(thread_loop_);
      thread_loop_ = nullptr;
      return false;
    }

    // Start the thread loop.
    if (pw_thread_loop_start(thread_loop_) < 0) {
      pw_context_destroy(context_);
      context_ = nullptr;
      pw_thread_loop_destroy(thread_loop_);
      thread_loop_ = nullptr;
      return false;
    }

    // Lock the thread loop for stream creation.
    pw_thread_loop_lock(thread_loop_);

    // Create the Pipewire stream.
    stream_ = pw_stream_new_simple(
      pw_thread_loop_get_loop(thread_loop_),
      "xcamera-stream",
      pw_properties_new(
        PW_KEY_MEDIA_TYPE, "Video",
        PW_KEY_MEDIA_CATEGORY, "Capture",
        nullptr
      ),
      &stream_events,
      this
    );

    if (!stream_) {
      pw_thread_loop_unlock(thread_loop_);
      StopStream();
      return false;
    }

    // Setup media format parameters (RGB raw format).
    uint8_t buffer[1024];
    struct spa_pod_builder b = SPA_POD_BUILDER_INIT(buffer, sizeof(buffer));
    const struct spa_pod* params[1];
    params[0] = (const struct spa_pod*)spa_pod_builder_add_object(
      &b,
      SPA_TYPE_OBJECT_Format,
      SPA_PARAM_EnumFormat,
      SPA_FORMAT_mediaType, SPA_POD_Id(SPA_MEDIA_TYPE_video),
      SPA_FORMAT_mediaSubtype, SPA_POD_Id(SPA_MEDIA_SUBTYPE_raw),
      SPA_FORMAT_VIDEO_format, SPA_POD_Id(SPA_VIDEO_FORMAT_RGB)
    );

    // Connect the stream to the Pipewire graph.
    int res = pw_stream_connect(
      stream_,
      PW_DIRECTION_INPUT,
      PW_ID_ANY,
      static_cast<pw_stream_flags>(PW_STREAM_FLAG_AUTOCONNECT | PW_STREAM_FLAG_MAP_BUFFERS),
      params,
      1
    );

    // Unlock the thread loop.
    pw_thread_loop_unlock(thread_loop_);

    if (res < 0) {
      StopStream();
      return false;
    }

    is_streaming_ = true;
    return true;
  }

  /**
   * @brief Stops the video capture stream.
   *
   * This method halts frame capture, destroys the Pipewire stream,
   * context, and thread loop, and releases all associated resources.
   */
  void PipewireDriver::StopStream() {
    if (!is_streaming_) return;

    // Stop the thread loop if it exists.
    if (thread_loop_) {
      pw_thread_loop_stop(thread_loop_);
    }

    // Destroy the stream if it exists.
    if (stream_) {
      pw_stream_destroy(stream_);
      stream_ = nullptr;
    }

    // Destroy the context if it exists.
    if (context_) {
      pw_context_destroy(context_);
      context_ = nullptr;
    }

    // Destroy the thread loop if it exists.
    if (thread_loop_) {
      pw_thread_loop_destroy(thread_loop_);
      thread_loop_ = nullptr;
    }

    is_streaming_ = false;
  }

  /**
   * @brief Checks if the stream is currently active.
   *
   * @return true if streaming is active, false otherwise.
   */
  bool PipewireDriver::IsStreaming() const {
    return is_streaming_;
  }

  /**
   * @brief Static callback for stream parameter changes.
   *
   * This callback is invoked by Pipewire when stream parameters change.
   * It updates the driver's internal width, height, and stride values.
   *
   * @param data User data pointer (PipewireDriver instance).
   * @param id   The parameter ID that changed.
   * @param param The new parameter value in POD format.
   */
  void PipewireDriver::OnStreamParamChanged(
    void* data,
    uint32_t id,
    const struct spa_pod* param
  ) {
    PipewireDriver* self = static_cast<PipewireDriver*>(data);
    if (!param || id != SPA_PARAM_Format) return;

    // Parse the video format information.
    struct spa_video_info_raw info;
    if (spa_format_video_raw_parse(param, &info) < 0) return;

    // Update frame geometry.
    self->width_ = info.size.width;
    self->height_ = info.size.height;
    self->stride_ = self->width_ * 3; // RGB stride (3 bytes per pixel).
  }

  /**
   * @brief Static callback for stream processing.
   *
   * This callback is invoked by Pipewire when new frames are available.
   * It dequeues the buffer, constructs a PipewireFrame, and invokes
   * the user callback.
   *
   * @param data User data pointer (PipewireDriver instance).
   */
  void PipewireDriver::OnStreamProcess(void* data) {
    PipewireDriver* self = static_cast<PipewireDriver*>(data);

    // Dequeue a buffer from the stream.
    struct pw_buffer* b = pw_stream_dequeue_buffer(self->stream_);
    if (!b) return;

    struct spa_buffer* buf = b->buffer;

    // Skip empty frames.
    if (buf->datas[0].chunk->size == 0) {
      pw_stream_queue_buffer(self->stream_, b);
      return;
    }

    // Get the frame data pointer.
    uint8_t* ptr = static_cast<uint8_t*>(buf->datas[0].data);

    // Invoke the user callback if valid.
    if (ptr && self->callback_) {
      PipewireFrame frame{};

      frame.data = ptr;
      frame.size = buf->datas[0].chunk->size;
      frame.width = self->width_;
      frame.height = self->height_;
      frame.stride = self->stride_;
      frame.dma_buf_fd = buf->datas[0].type == SPA_DATA_DmaBuf ? buf->datas[0].fd : -1;

      self->callback_(frame);
    }

    // Queue the buffer back to the stream.
    pw_stream_queue_buffer(self->stream_, b);
  }
} // namespace XCamera::Data::Drivers::Pipewire
