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
#include <queue>
#include <condition_variable>
#include <wels/codec_api.h>

#include "../../domain/repositories/stream_repository.h"
#include "../drivers/v4l2/virtual_camera_sink.h"
#include "../processors/assist/camera_assist_overlays.h"
#include "../processors/effects/chroma_key_engine.h"
#include "../processors/effects/clahe_enhancer.h"
#include "../processors/geometry/digital_zoom_engine.h"
#include "../processors/geometry/fisheye_corrector.h"
#include "../processors/assist/motion_detector.h"
#include "../processors/compositor/multi_cam_compositor.h"
#include "../processors/compositor/osd_compositor.h"
#include "../models/circular_mp4_buffer.h"
#include "../encoders/hw_video_encoder.h"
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
        std::function<void(
          const uint8_t* bytes,
          uint32_t width,
          uint32_t height,
          int64_t timestampUs,
          uintptr_t nativeBufferAddress
        )> callback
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

      /**
       * @brief Configures frame rotation and horizontal mirroring.
       *
       * @param textureId The target texture ID.
       * @param rotation Rotation in degrees (0, 90, 180, or 270).
       * @param mirror True to enable horizontal mirroring, false to disable.
       */
      void SetRotationAndMirror(int64_t textureId, int rotation, bool mirror) override;

      /**
       * @brief Retrieves performance statistics for the active stream.
       *
       * @param textureId The target texture ID.
       * @param outFps Output pointer to copy current FPS value.
       * @param outLatencyMs Output pointer to copy frame processing latency in ms.
       * @param outDropped Output pointer to copy total dropped frames count.
       * @return True if metrics were successfully read, false otherwise.
       */
      bool GetPerformanceMetrics(int64_t textureId, double* outFps, double* outLatencyMs, uint32_t* outDropped) override;

      /**
       * @brief Saves circular pre-roll video buffer to a specified output file path.
       *
       * @param textureId The target texture ID.
       * @param outputPath Output path to save the pre-roll MP4 file.
       * @param durationSeconds Duration of video to save in seconds.
       * @return Path to the saved video file or empty string on failure.
       */
      std::string SavePreRollVideo(int64_t textureId, const std::string& outputPath, uint32_t durationSeconds) override;

      /**
       * @brief Starts real-time pixel differencing motion detection.
       *
       * @param textureId The target texture ID.
       * @param threshold Sensitivity threshold between 1 and 255.
       * @param callback Callback function invoked with the calculated motion score.
       */
      void StartMotionDetection(int64_t textureId, uint8_t threshold, std::function<void(double motionScore)> callback) override;

      /**
       * @brief Stops motion detection for the active stream.
       *
       * @param textureId The target texture ID.
       */
      void StopMotionDetection(int64_t textureId) override;

      /**
       * @brief Initializes and starts streaming frame data to a V4L2 loopback virtual camera sink.
       *
       * @param textureId The target texture ID.
       * @param deviceNode The file path of the V4L2 loopback sink node (e.g. "/dev/video2").
       * @return True if virtual camera started successfully, false otherwise.
       */
      bool StartVirtualCamera(int64_t textureId, const std::string& deviceNode) override;

      /**
       * @brief Stops virtual camera sink streaming.
       *
       * @param textureId The target texture ID.
       */
      void StopVirtualCamera(int64_t textureId) override;

      /**
       * @brief Sets watermark configuration parameters.
       *
       * @param textureId The target texture ID.
       * @param text Text to display as a watermark overlay.
       * @param enableTimestamp True to burn timestamp, false to disable.
       */
      void SetWatermarkConfig(int64_t textureId, const std::string& text, bool enableTimestamp) override;

      /**
       * @brief Configures digital zoom level and pan offsets.
       *
       * @param textureId The target texture ID.
       * @param zoom Zoom multiplier level (1.0x to 8.0x).
       * @param panX Horizontal pan offset from -1.0 to 1.0.
       * @param panY Vertical pan offset from -1.0 to 1.0.
       */
      void SetDigitalZoom(int64_t textureId, double zoom, double panX, double panY) override;

      /**
       * @brief Configures real-time camera assist overlays (Focus Peaking / Zebra Stripes).
       *
       * @param textureId The target texture ID.
       * @param focusPeaking True to draw focus peaking cyan outlines.
       * @param zebraStripes True to overlay moving diagonal stripes on overexposed pixels.
       */
      void SetCameraAssistOverlays(int64_t textureId, bool focusPeaking, bool zebraStripes) override;

      /**
       * @brief Configures night-vision contrast enhancement filter.
       *
       * @param textureId The target texture ID.
       * @param enable True to activate ClaheEnhancer night vision, false to deactivate.
       */
      void SetNightVision(int64_t textureId, bool enable) override;

      /**
       * @brief Configures chroma key green screen background removal filter.
       *
       * @param textureId The target texture ID.
       * @param enable True to replace green pixels with transparency, false to disable.
       */
      void SetChromaKey(int64_t textureId, bool enable) override;

      /**
       * @brief Configures radial barrel distortion correction.
       *
       * @param textureId The target texture ID.
       * @param enable True to undistort wide angle lens barrel curved lines, false to disable.
       */
       void SetFisheyeCorrection(int64_t textureId, bool enable) override;
       void SetCompositorLayout(int64_t textureId, int layoutMode) override;
 
       bool StartRtspServer(int64_t textureId, int port, const std::string& path) override;
       void StopRtspServer(int64_t textureId) override;
       bool StartHttpMjpegServer(int64_t textureId, int port, const std::string& path) override;
       void StopHttpMjpegServer(int64_t textureId) override;

       /**
        * @brief Exports V4L2 buffer file descriptor (DMA-BUF) for external zero-copy sharing.
        *
        * @param textureId The target texture ID.
        * @param bufferIndex V4L2 queue index of the buffer to export.
        * @return Exported file descriptor >= 0, or -1 on failure.
        */
       int ExportDmaBuf(int64_t textureId, uint32_t bufferIndex) override;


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

        // Rotation and Mirroring
        int rotation;                                ///< Frame rotation (0, 90, 180, 270 degrees).
        bool mirror;                                 ///< Horizontal mirror flag.
        std::vector<uint8_t> rotated_abgr_buffer;    ///< Buffer for rotated/mirrored frames.

        // Recording State
        std::mutex record_mutex;                     ///< Mutex for recording operations.
        std::string record_file_path;                ///< Output file path for recording.
        std::atomic<bool> is_recording;              ///< Recording state flag.
        std::atomic<bool> is_recording_paused;       ///< Recording paused flag.
        bool audio_enabled;                          ///< Flag indicating if audio is enabled for this recording.
        std::unique_ptr<XCamera::Data::Encoders::HwVideoEncoder> video_encoder; ///< Video encoder (Hardware or Software fallback).
        MP4E_mux_t* mp4_mux;                         ///< MP4 muxer context.
        mp4_h26x_writer_t mp4_writer;                ///< MP4 writer for H.26x streams.
        FILE* mp4_file;                              ///< Output file handle.
        uint32_t frame_index;                        ///< Current frame index.
        bool checked_sps;                            ///< Flag indicating if SPS header was validated.
        int64_t start_time_ms;                       ///< Recording start timestamp.
        int64_t last_frame_time_ms;                  ///< Simple timestamp of last frame.
        
        // Background Thread Video Recording Queue
        std::thread record_thread;                   ///< Background thread for video encoding.
        std::atomic<bool> record_thread_running;     ///< Thread running state flag.
        std::queue<std::vector<uint8_t>> record_queue; ///< Queue of raw ABGR frames.
        std::mutex record_queue_mutex;               ///< Mutex for frame queue protection.
        std::condition_variable record_queue_cv;     ///< Condition variable for new frames.

        // Performance metrics
        std::atomic<double> current_fps{0.0};              ///< Calculated real-time frame rate.
        std::atomic<double> current_latency_ms{0.0};       ///< Latency of frame processing in milliseconds.
        std::atomic<uint32_t> dropped_frames_count{0};     ///< Total count of dropped frames.
        int64_t last_fps_calc_time_ms{0};                  ///< Last timestamp when FPS was calculated.
        uint32_t fps_frame_count{0};                       ///< Frame count within current FPS calculation interval.

        // Phase 3 Pre-Roll Ring Buffer
        XCamera::Data::Models::CircularMp4Buffer pre_roll_buffer{30}; ///< Circular buffer storing pre-roll video packets.

        // Active feature state tracking for DMA-BUF bypass decision
        std::atomic<bool> is_motion_detection_active{false};    ///< Motion detection activation flag.
        std::atomic<bool> is_image_streaming_active{false};     ///< Image streaming callback activation flag.
        std::atomic<bool> is_night_vision_active{false};        ///< Night vision contrast filter activation flag.
        std::atomic<bool> is_chroma_key_active{false};          ///< Chroma key background filter activation flag.
        std::atomic<bool> is_fisheye_correction_active{false};  ///< Fisheye distortion correction filter activation flag.
        std::atomic<bool> is_focus_peaking_active{false};       ///< Focus peaking assist filter activation flag.
        std::atomic<bool> is_zebra_stripes_active{false};       ///< Zebra stripes assist filter activation flag.
        std::atomic<bool> is_osd_timestamp_active{true};        ///< Timestamp OSD burn filter activation flag.
        std::atomic<double> zoom_level{1.0};                    ///< Active digital zoom multiplier value.
        std::atomic<int> compositor_layout{0};                  ///< Active multi-camera layout mode.

        // Phase 4 Motion Detector & Virtual Camera Sink
        XCamera::Data::Processors::Assist::MotionDetector motion_detector{25};  ///< Motion detector engine.
        XCamera::Data::Drivers::V4L2::VirtualCameraSink virtual_sink;           ///< V4L2 virtual loopback sink.
        std::function<void(double motionScore)> motion_callback;                ///< Callback invoked when motion is detected.

        // Phase 5.1, 5.2, 5.3 Processors
        XCamera::Data::Processors::Compositor::OsdCompositor osd_compositor;            ///< OsdCompositor instance.
        XCamera::Data::Processors::Geometry::DigitalZoomEngine zoom_engine;             ///< DigitalZoomEngine instance.
        XCamera::Data::Processors::Assist::CameraAssistOverlays assist_overlays;        ///< CameraAssistOverlays instance.
        XCamera::Data::Processors::Effects::ClaheEnhancer clahe_enhancer;               ///< ClaheEnhancer instance.
        XCamera::Data::Processors::Effects::ChromaKeyEngine chroma_key_engine;          ///< ChromaKeyEngine instance.
        XCamera::Data::Processors::Geometry::FisheyeCorrector fisheye_corrector;        ///< FisheyeCorrector instance.
        XCamera::Data::Processors::Compositor::MultiCamCompositor multi_cam_compositor; ///< MultiCamCompositor instance.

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
        std::function<void(
          const uint8_t* bytes,
          uint32_t width,
          uint32_t height,
          int64_t timestampUs,
          uintptr_t nativeBufferAddress
        )> image_stream_callback;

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

        /**
         * @brief Background thread video recording loop.
         *
         * Continuously dequeues captured video frames, encodes them to H.264
         * using the active hardware or software encoder, and writes them to the MP4 file.
         */
        void RecordLoop();

        // Network Server / Client additions
        std::atomic<bool> http_server_running{false};
        int http_server_port{0};
        std::string http_server_path;
        int http_listen_fd{-1};
        std::thread http_server_thread;
        std::vector<int> http_client_sockets;
        std::mutex http_clients_mutex;

        std::atomic<bool> rtsp_server_running{false};
        int rtsp_server_port{0};
        std::string rtsp_server_path;
        int rtsp_listen_fd{-1};
        std::thread rtsp_server_thread;
        std::vector<int> rtsp_client_sockets;
        std::mutex rtsp_clients_mutex;

        uint16_t rtsp_rtp_seq{0};
        uint32_t rtsp_rtp_ts{0};
        uint32_t rtsp_ssrc{0x12345678};

        bool is_ip_camera{false};
        std::string ip_camera_url;

        void HttpMjpegServerLoop();
        void RtspServerLoop();
        void IpCameraClientLoop();
        void SendH264NalusRtp(const std::vector<uint8_t>& nalu_data);
        void SendNaluRtp(const uint8_t* nalu, size_t size);
      };


      std::unordered_map<int64_t, std::unique_ptr<ActiveStream>> active_streams_; ///< Map of active streams by texture ID.
      std::mutex streams_mutex_;                                                  ///< Mutex for thread-safe stream access.
  };
} // namespace XCamera::Data::Repositories

#endif // XCAMERA_DATA_REPOSITORIES_STREAM_REPOSITORY_IMPL_H_
