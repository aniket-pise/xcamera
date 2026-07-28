// linux/src/data/drivers/pipewire/pipewire_driver.h

#ifndef XCAMERA_DATA_DRIVERS_PIPEWIRE_PIPEWIRE_DRIVER_H_
#define XCAMERA_DATA_DRIVERS_PIPEWIRE_PIPEWIRE_DRIVER_H_

#include <atomic>
#include <cstdint>
#include <functional>
#include <pipewire/pipewire.h>
#include <spa/param/video/format-utils.h>

namespace XCamera::Data::Drivers::Pipewire {
  /**
   * @brief Represents a single video frame captured from a Pipewire stream.
   *
   * This structure holds the raw video frame data along with its metadata,
   * including dimensions, stride, and optional DMA-BUF file descriptor.
   */
  struct PipewireFrame {
    const uint8_t* data;     ///< Pointer to the frame pixel data.
    size_t size;             ///< Size of the frame data in bytes.
    uint32_t width;          ///< Frame width in pixels.
    uint32_t height;         ///< Frame height in pixels.
    uint32_t stride;         ///< Number of bytes per row (may include padding).
    int dma_buf_fd;          ///< DMA-BUF file descriptor for zero-copy (or -1 if not used).
  };

  /**
   * @brief Driver class for interacting with the Pipewire multimedia framework.
   *
   * This class provides a high-level interface for capturing video streams
   * using Pipewire, the next-generation multimedia framework for Linux.
   *
   * PipewireDriver handles the setup and teardown of the Pipewire context,
   * thread loop, and stream. It supports capturing video frames with a
   * callback-based API.
   *
   * Typical use cases:
   * - Capturing video from webcams or screen capture sources
   * - Streaming video data for processing or encoding
   * - Integration with Flutter textures for preview rendering
   */
  class PipewireDriver {
    public:
      /**
       * @brief Constructs a PipewireDriver instance.
       *
       * Initializes internal state but does not initialize the Pipewire
       * library. Call Initialize() before starting the stream.
       */
      PipewireDriver();

      /**
       * @brief Destructor.
       *
       * Cleans up all Pipewire resources. Automatically calls StopStream()
       * if streaming is active.
       */
      ~PipewireDriver();

      /**
       * @brief Initializes the Pipewire library and context.
       *
       * This method must be called before calling StartStream().
       * It sets up the Pipewire main loop and context.
       *
       * @return true if initialization succeeded, false otherwise.
       */
      bool Initialize();

      /**
       * @brief Starts the video capture stream.
       *
       * Begins capturing video frames from the Pipewire source. Each frame
       * is delivered to the provided callback function.
       *
       * @param callback Function called for each captured frame.
       *                 Receives a const reference to PipewireFrame.
       *
       * @return true if streaming started successfully, false otherwise.
       *
       * @throws PipewireException if the stream cannot be started due to
       *         device or system errors.
       */
      bool StartStream(std::function<void(const PipewireFrame&)> callback);

      /**
       * @brief Stops the video capture stream.
       *
       * Halts frame capture and cleans up the Pipewire stream resources.
       * The stream can be restarted with StartStream().
       */
      void StopStream();

      /**
       * @brief Checks if the stream is currently active.
       *
       * @return true if streaming is active, false otherwise.
       */
      bool IsStreaming() const;

      /**
       * @brief Static callback for stream parameter changes.
       *
       * This callback is invoked by Pipewire when stream parameters change.
       *
       * @param data User data pointer (typically the PipewireDriver instance).
       * @param id   The parameter ID that changed.
       * @param param The new parameter value in POD format.
       */
      static void OnStreamParamChanged(void* data, uint32_t id, const struct spa_pod* param);

      /**
       * @brief Static callback for stream processing.
       *
       * This callback is invoked by Pipewire when new frames are available
       * or when the stream needs processing.
       *
       * @param data User data pointer (typically the PipewireDriver instance).
       */
      static void OnStreamProcess(void* data);

    private:
      std::atomic<bool> is_streaming_{false};                  ///< Atomic flag indicating streaming state.
      std::function<void(const PipewireFrame&)> callback_;     ///< User-provided frame callback.

      struct pw_thread_loop* thread_loop_{nullptr};            ///< Pipewire thread loop for async processing.
      struct pw_context* context_{nullptr};                    ///< Pipewire context holding the connection.
      struct pw_stream* stream_{nullptr};                      ///< Pipewire video stream handle.

      uint32_t width_{640};                                    ///< Current frame width (default: 640).
      uint32_t height_{480};                                   ///< Current frame height (default: 480).
      uint32_t stride_{0};                                     ///< Current frame stride in bytes.
  };
} // namespace XCamera::Data::Drivers::Pipewire

#endif // XCAMERA_DATA_DRIVERS_PIPEWIRE_PIPEWIRE_DRIVER_H_