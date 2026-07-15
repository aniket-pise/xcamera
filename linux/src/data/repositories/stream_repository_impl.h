// linux/src/data/repositories/stream_repository_impl.h

#ifndef XCAMERA_DATA_REPOSITORIES_STREAM_REPOSITORY_IMPL_H_
#define XCAMERA_DATA_REPOSITORIES_STREAM_REPOSITORY_IMPL_H_

#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>
#include <wels/codec_api.h>

#include "../../../src/domain/repositories/stream_repository.h"
#include "../../../third_party/minimp4/minimp4.h"
#include "../../../third_party/miniaudio/miniaudio.h"
#include "../../../third_party/vo-aacenc/common/include/voAAC.h"

namespace XCamera::Data::Repositories {
  /**
   * @brief Concrete implementation of the StreamRepository interface.
   *
   * This class implements the domain stream repository interface by managing
   * video capture streaming, snapshot capture, and H.264 video recording
   * operations. It coordinates with the V4L2 driver for device interaction,
   * XCameraTexture for frame rendering, and OpenH264 for video encoding.
   *
   * The implementation manages active stream sessions, each associated with
   * a unique texture ID, and provides thread-safe access to stream operations.
   */
  class StreamRepositoryImpl : public Domain::Repositories::StreamRepository {
    public:
      /**
       * @brief Default constructor.
       */
      StreamRepositoryImpl() = default;

      /**
       * @brief Destructor.
       *
       * Cleans up all active streams and releases associated resources.
       */
      ~StreamRepositoryImpl() override;

      /**
       * @brief Starts the video capture stream with the specified parameters.
       *
       * @param deviceNode The system file path to the camera device.
       * @param width The target frame width in pixels.
       * @param height The target frame height in pixels.
       * @param pixelFormat The FourCC format specifier code.
       * @param texture The Flutter texture object to render frames to.
       * @param textureRegistrar The Flutter texture registrar for registration.
       *
       * @return true if streaming started successfully, false otherwise.
       */
      bool StartStreaming(
        const std::string& deviceNode,
        uint32_t width,
        uint32_t height,
        uint32_t pixelFormat,
        XCameraTexture* texture,
        FlTextureRegistrar* textureRegistrar
      ) override;

      /**
       * @brief Pauses the camera preview updates.
       *
       * This method temporarily suspends the rendering of camera frames to
       * the texture without stopping the underlying capture stream. The
       * preview can be resumed later with ResumePreview.
       *
       * @param textureId The target texture ID to pause preview for.
       */
      void PausePreview(int64_t textureId) override;

      /**
       * @brief Resumes the camera preview updates after a pause.
       *
       * This method resumes rendering camera frames to the texture after a
       * previous call to PausePreview. The capture stream continues running
       * during the pause, so preview updates resume immediately.
       *
       * @param textureId The target texture ID to resume preview for.
       */
      void ResumePreview(int64_t textureId) override;

      /**
       * @brief Starts raw image streaming of video frames.
       *
       * This method registers a callback function that will be invoked for
       * each captured video frame, delivering raw RGBA pixel data. The image
       * stream is independent of the preview texture, allowing simultaneous
       * preview rendering and raw frame processing.
       *
       * @param textureId The target texture ID to start image stream for.
       * @param callback The callback function invoked on every new frame.
       *                 Receives RGBA pixel data, width, and height.
       */
      void StartImageStream(
        int64_t textureId,
        std::function<void(const uint8_t* bytes, uint32_t width, uint32_t height)> callback
      ) override;

      /**
       * @brief Stops raw image streaming of video frames.
       *
       * This method stops the image stream associated with the specified
       * texture ID. The callback registered with StartImageStream will no
       * longer be invoked after this call.
       *
       * @param textureId The target texture ID to stop image stream for.
       */
      void StopImageStream(int64_t textureId) override;

      /**
       * @brief Captures a still snapshot from the active camera stream.
       *
       * @param textureId The target texture ID to capture from.
       * @param outBuffer Output pointer to the captured RGBA data.
       * @param outWidth Output pointer to the image width.
       * @param outHeight Output pointer to the image height.
       *
       * @return true if the picture was captured successfully, false otherwise.
       */
      bool TakePicture(
        int64_t textureId,
        uint8_t** outBuffer,
        uint32_t* outWidth,
        uint32_t* outHeight
      ) override;

      /**
       * @brief Starts an H.264 video recording session to a file.
       *
       * @param textureId The target texture ID to record from.
       * @param enableAudio Whether to enable audio recording.
       *
       * @return true if recording started successfully, false otherwise.
       */
      bool StartRecording(int64_t textureId, bool enableAudio) override;

      /**
       * @brief Pauses the active video recording session.
       *
       * @param textureId The target texture ID of the recording session to pause.
       */
      void PauseRecording(int64_t textureId) override;

      /**
       * @brief Resumes a paused video recording session.
       *
       * @param textureId The target texture ID of the recording session to resume.
       */
      void ResumeRecording(int64_t textureId) override;

      /**
       * @brief Stops the active video recording session.
       *
       * @param textureId The target texture ID of the recording session to stop.
       *
       * @return The file path of the recorded video.
       */
      std::string StopRecording(int64_t textureId) override;

      /**
       * @brief Stops the active video streaming session.
       *
       * @param textureId The target texture ID to stop streaming.
       */
      void StopStreaming(int64_t textureId) override;

    private:
      /**
       * @brief Callback function for miniaudio audio capture.
       *
       * This static callback is invoked by miniaudio when new audio samples
       * are captured from the microphone. It forwards the PCM data to the
       * AAC encoder for the active recording session.
       *
       * @param pDevice Pointer to the miniaudio device structure.
       * @param pOutput Output buffer (unused for capture).
       * @param pInput Input buffer containing captured PCM samples.
       * @param frameCount Number of audio frames captured.
       */
      static void AudioCaptureCallback(
        ma_device* pDevice,
        void* pOutput,
        const void* pInput,
        ma_uint32 frameCount
      );

      /**
       * @brief Represents a V4L2 memory buffer.
       */
      struct Buffer {
        void* start;     ///< Pointer to the buffer data.
        size_t length;   ///< Length of the buffer in bytes.
      };

      /**
       * @brief Represents an active video stream session.
       *
       * This structure holds all state associated with a single streaming
       * session, including V4L2 device handle, texture reference, capture
       * thread, and recording state.
       */
      struct ActiveStream {
        int fd;                                      ///< V4L2 device file descriptor.
        uint32_t width;                              ///< Frame width in pixels.
        uint32_t height;                             ///< Frame height in pixels.
        uint32_t pixel_format;                       ///< FourCC pixel format code.
        XCameraTexture* texture;                     ///< Flutter texture for rendering.
        FlTextureRegistrar* texture_registrar;       ///< Flutter texture registrar.
        std::vector<Buffer> buffers;                 ///< V4L2 memory buffers.
        std::thread capture_thread;                  ///< Background capture thread.
        std::atomic<bool> is_streaming;              ///< Streaming state flag.

        /**
         * @brief Flag indicating whether preview updates are paused.
         *
         * When true, camera frames continue to be captured but are not
         * rendered to the texture. The preview can be resumed with
         * ResumePreview.
         */
        std::atomic<bool> is_preview_paused;         ///< Preview paused flag.

        // Recording State
        std::mutex record_mutex;                     ///< Mutex for recording operations.
        std::string record_file_path;                ///< Output file path for recording.
        std::atomic<bool> is_recording;              ///< Recording state flag.
        std::atomic<bool> is_recording_paused;       ///< Recording paused flag.
        bool audio_enabled;                          ///< Flag indicating if audio is enabled for this recording.
        ISVCEncoder* encoder;                        ///< OpenH264 video encoder.
        MP4E_mux_t* mp4_mux;                         ///< MP4 muxer context.
        mp4_h26x_writer_t mp4_writer;                ///< MP4 writer for H.26x streams.
        FILE* mp4_file;                              ///< Output file handle.
        uint32_t frame_index;                        ///< Current frame index.
        int64_t start_time_ms;                       ///< Recording start timestamp.
        int64_t last_frame_time_ms;                  ///< Simple timestamp of last frame.

        /**
         * @brief Miniaudio capture device for recording audio.
         *
         * This device captures audio from the system microphone and feeds
         * PCM samples to the AAC encoder during video recording.
         */
        ma_device audio_device;

        /**
         * @brief Flag indicating whether the audio device has been initialized.
         *
         * Used to track the initialization state of the audio capture device
         * to avoid re-initialization or to properly clean up.
         */
        bool audio_device_initialized;

        /**
         * @brief VisualOn AAC encoder API structure.
         *
         * This structure contains function pointers and configuration for
         * the AAC encoder used to compress audio captured from the microphone.
         */
        VO_AUDIO_CODECAPI audio_encoder_api;
        VO_MEM_OPERATOR audio_mem_operator;          ///< Persistent custom memory operator for AAC encoder.

        /**
         * @brief VisualOn encoder context handle.
         *
         * This opaque handle represents the AAC encoder instance used for
         * compressing audio samples during recording.
         */
        VO_HANDLE audio_encoder;

        /**
         * @brief MP4 track ID for the audio track.
         *
         * This identifier is used to associate the encoded audio data with
         * the correct track in the MP4 muxer.
         */
        int audio_track_id;

        /**
         * @brief Buffer to accumulate PCM samples before encoding.
         *
         * This buffer stores incoming audio samples until enough are collected
         * to fill a single AAC frame for encoding.
         */
        std::vector<int16_t> audio_input_buffer;

        // Pre-allocated YUV Planes
        std::vector<uint8_t> y_plane;                ///< Y plane buffer for YUV conversion.
        std::vector<uint8_t> u_plane;                ///< U plane buffer for YUV conversion.
        std::vector<uint8_t> v_plane;                ///< V plane buffer for YUV conversion.
        std::vector<uint8_t> temp_conversion_buffer; ///< Pre-allocated buffer for intermediate conversions.

        /**
         * @brief Callback function for real-time image processing.
         *
         * This callback is invoked for each captured video frame when image
         * streaming is active. It delivers raw RGBA pixel data along with
         * the frame dimensions.
         *
         * The callback is called from the capture thread and should return
         * quickly to avoid blocking the frame capture loop. Heavy processing
         * should be offloaded to a separate thread.
         *
         * Set this callback using StartImageStream and clear it with
         * StopImageStream.
         */
        std::function<void(const uint8_t* bytes, uint32_t width, uint32_t height)> image_stream_callback;

        /**
         * @brief Constructor initializes the active stream state.
         */
        ActiveStream();

        /**
         * @brief Destructor cleans up stream resources.
         */
        ~ActiveStream();

        /**
         * @brief Main capture loop running in a background thread.
         *
         * Continuously captures frames from the V4L2 device and updates
         * the texture with new frame data.
         */
        void CaptureLoop();
      };

      std::unordered_map<int64_t, std::unique_ptr<ActiveStream>> active_streams_; ///< Map of active streams by texture ID.
      std::mutex streams_mutex_;                                                  ///< Mutex for thread-safe stream access.
  };
} // namespace XCamera::Data::Repositories

#endif // XCAMERA_DATA_REPOSITORIES_STREAM_REPOSITORY_IMPL_H_