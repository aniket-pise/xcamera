// linux/src/domain/repositories/stream_repository.h

#ifndef XCAMERA_DOMAIN_REPOSITORIES_STREAM_REPOSITORY_H_
#define XCAMERA_DOMAIN_REPOSITORIES_STREAM_REPOSITORY_H_

#include <cstdint>
#include <functional>
#include <string>

// Forward declarations of Flutter native types to minimize dependencies
typedef struct _XCameraTexture XCameraTexture;
typedef struct _FlTextureRegistrar FlTextureRegistrar;

namespace XCamera::Domain::Repositories {
  /**
   * @brief Repository interface for camera streaming and recording operations.
   *
   * This interface defines the contract for video streaming, snapshot capture,
   * and recording operations in the domain layer. It abstracts the underlying
   * platform-specific implementations for V4L2 streaming mechanics and
   * video capture operations.
   *
   * Implementations of this interface are responsible for managing stream
   * lifecycle, frame capture, and video recording sessions.
   */
  class StreamRepository {
    public:
      virtual ~StreamRepository() = default;

      /**
       * @brief Starts the video capture stream with the specified parameters.
       *
       * This method opens the camera device, configures the stream parameters,
       * and starts the background capture thread.
       *
       * @param deviceNode The system file path to the camera device
       *                   (e.g., "/dev/video0").
       * @param width The target frame width in pixels.
       * @param height The target frame height in pixels.
       * @param pixelFormat The FourCC format specifier code.
       * @param texture The Flutter texture object to render frames to.
       * @param textureRegistrar The Flutter texture registrar for registration.
       *
       * @return true if streaming started successfully, false otherwise.
       *
       * @throws CameraException if streaming fails due to invalid parameters,
       *         device disconnection, or resource allocation failures.
       */
      virtual bool StartStreaming(
        const std::string& deviceNode,
        uint32_t width,
        uint32_t height,
        uint32_t pixelFormat,
        XCameraTexture* texture,
        FlTextureRegistrar* textureRegistrar
      ) = 0;

      /**
       * @brief Pauses the camera preview updates.
       *
       * This method temporarily suspends the rendering of camera frames to
       * the texture without stopping the underlying capture stream. The preview
       * can be resumed later with ResumePreview.
       *
       * This is useful for scenarios where the preview needs to be temporarily
       * hidden, such as when navigating away from the camera screen or when
       * the application goes into the background.
       *
       * @param textureId The target texture ID to pause preview for.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID or system-level errors.
       */
      virtual void PausePreview(int64_t textureId) = 0;

      /**
       * @brief Resumes the camera preview updates after a pause.
       *
       * This method resumes rendering camera frames to the texture after a
       * previous call to PausePreview. The capture stream continues running
       * during the pause, so preview updates resume immediately.
       *
       * @param textureId The target texture ID to resume preview for.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID or system-level errors.
       */
      virtual void ResumePreview(int64_t textureId) = 0;

      /**
       * @brief Starts raw image streaming of video frames.
       *
       * This method registers a callback function that will be invoked for
       * each captured video frame, delivering raw image data in RGBA format
       * along with frame metadata.
       *
       * The image stream is independent of the preview texture, allowing
       * simultaneous preview rendering and raw frame processing. This is
       * useful for applications that need to process frames for computer
       * vision, image analysis, or custom encoding.
       *
       * @param textureId The target texture ID to start image stream for.
       * @param callback Callback function invoked on every new frame.
       *                 Receives RGBA pixel data, width, height, timestamp,
       *                 and native buffer address. The callback is invoked
       *                 from a background thread and should return quickly
       *                 to avoid blocking the capture loop.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID, device disconnection, or system-level errors.
       */
      virtual void StartImageStream(
        int64_t textureId,
        std::function<void(
          const uint8_t* bytes,
          uint32_t width,
          uint32_t height,
          int64_t timestampUs,
          uintptr_t nativeBufferAddress
        )> callback
      ) = 0;

      /**
       * @brief Stops raw image streaming of video frames.
       *
       * This method stops the image stream associated with the specified
       * texture ID. The callback registered with StartImageStream will no
       * longer be invoked after this call.
       *
       * Stopping the image stream conserves resources and prevents
       * unnecessary frame processing when raw data is no longer needed.
       *
       * @param textureId The target texture ID to stop image stream for.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID or system-level errors.
       */
      virtual void StopImageStream(int64_t textureId) = 0;

      /**
       * @brief Captures a still snapshot from the active camera stream.
       *
       * This method captures the current frame from the video stream and
       * returns it as raw RGBA pixel data.
       *
       * @param textureId The target texture ID to capture from.
       * @param outBuffer Pointer to a buffer pointer that will be set to the
       *                  captured RGBA pixel data. The caller is responsible
       *                  for freeing this buffer.
       * @param outWidth Pointer to a uint32_t that will be set to the width
       *                 of the captured image in pixels.
       * @param outHeight Pointer to a uint32_t that will be set to the height
       *                  of the captured image in pixels.
       *
       * @return true if the picture was captured successfully, false otherwise.
       *
       * @throws CameraException if capture fails due to invalid texture ID,
       *         no active stream, or memory allocation issues.
       */
      virtual bool TakePicture(
        int64_t textureId,
        uint8_t** outBuffer,
        uint32_t* outWidth,
        uint32_t* outHeight
      ) = 0;

      /**
       * @brief Starts an H.264 video recording session to a file.
       *
       * This method begins encoding and saving the video stream to a file
       * using the H.264 codec. Optionally enables audio capture from the
       * microphone when enableAudio is true.
       *
       * @param textureId The target texture ID to record from.
       * @param enableAudio Whether to capture and encode audio from the microphone.
       *
       * @return true if recording started successfully, false otherwise.
       *
       * @throws CameraException if recording fails due to invalid texture ID,
       *         no active stream, insufficient disk space, or encoding errors.
       */
      virtual bool StartRecording(
        int64_t textureId,
        bool enableAudio
      ) = 0;

      /**
       * @brief Pauses the active video recording session.
       *
       * This method temporarily suspends the video recording without
       * finalizing the output file. The recording can be resumed with
       * ResumeRecording.
       *
       * @param textureId The target texture ID of the recording session to pause.
       *
       * @throws CameraException if no active recording exists for the
       *         specified texture ID, or if the pause operation fails.
       */
      virtual void PauseRecording(int64_t textureId) = 0;

      /**
       * @brief Resumes a paused video recording session.
       *
       * This method resumes a previously paused video recording session.
       * The recording continues from where it was paused.
       *
       * @param textureId The target texture ID of the recording session to resume.
       *
       * @throws CameraException if no paused recording exists for the
       *         specified texture ID, or if the resume operation fails.
       */
      virtual void ResumeRecording(int64_t textureId) = 0;

      /**
       * @brief Stops the active video recording session.
       *
       * This method finalizes the video recording, closes the output file,
       * and returns the file path of the recorded video.
       *
       * @param textureId The target texture ID of the recording session to stop.
       *
       * @return The file path of the recorded video.
       *
       * @throws CameraException if no active recording exists for the
       *         specified texture ID, or if the stop operation fails.
       */
      virtual std::string StopRecording(int64_t textureId) = 0;

      /**
       * @brief Stops the active video streaming session.
       *
       * This method halts the video capture stream and releases device resources
       * while preserving the texture allocation for future streaming sessions.
       *
       * @param textureId The target texture ID to stop streaming.
       *
       * @throws CameraException if the stop operation fails due to invalid
       *         texture ID, no active stream to stop, or system-level errors.
       */
      virtual void StopStreaming(int64_t textureId) = 0;

      /**
       * @brief Sets the rotation and mirroring of the video stream.
       *
       * @param textureId The target texture ID.
       * @param rotation Rotation angle in degrees (0, 90, 180, 270).
       * @param mirror Whether to mirror the image horizontally.
       */
      virtual void SetRotationAndMirror(
        int64_t textureId,
        int rotation,
        bool mirror
      ) = 0;

      /**
       * @brief Retrieves performance metrics for the video stream.
       *
       * @param textureId The target texture ID.
       * @param outFps Output pointer for frames per second.
       * @param outLatencyMs Output pointer for latency in milliseconds.
       * @param outDropped Output pointer for dropped frame count.
       *
       * @return true if metrics were retrieved successfully, false otherwise.
       */
      virtual bool GetPerformanceMetrics(
        int64_t textureId,
        double* outFps,
        double* outLatencyMs,
        uint32_t* outDropped
      ) = 0;

      /**
       * @brief Saves a pre-roll video clip from the buffer.
       *
       * This method saves a video clip of the specified duration from
       * the pre-roll buffer to the output path.
       *
       * @param textureId The target texture ID.
       * @param outputPath The destination file path for the saved video.
       * @param durationSeconds The duration of the pre-roll clip in seconds.
       *
       * @return The file path of the saved video on success, empty string on failure.
       */
      virtual std::string SavePreRollVideo(
        int64_t textureId,
        const std::string& outputPath,
        uint32_t durationSeconds
      ) = 0;

      /**
       * @brief Starts motion detection on the video stream.
       *
       * @param textureId The target texture ID.
       * @param threshold Sensitivity threshold for motion detection (0-255).
       * @param callback Callback invoked with the motion score for each frame.
       */
      virtual void StartMotionDetection(
        int64_t textureId,
        uint8_t threshold,
        std::function<void(double motionScore)> callback
      ) = 0;

      /**
       * @brief Stops motion detection on the video stream.
       *
       * @param textureId The target texture ID.
       */
      virtual void StopMotionDetection(int64_t textureId) = 0;

      /**
       * @brief Starts streaming to a virtual camera device.
       *
       * @param textureId The target texture ID.
       * @param deviceNode The virtual camera device node (e.g., "/dev/video2").
       *
       * @return true if the virtual camera was started successfully, false otherwise.
       */
      virtual bool StartVirtualCamera(
        int64_t textureId,
        const std::string& deviceNode
      ) = 0;

      /**
       * @brief Stops streaming to the virtual camera device.
       *
       * @param textureId The target texture ID.
       */
      virtual void StopVirtualCamera(int64_t textureId) = 0;

      /**
       * @brief Sets the watermark configuration for the video stream.
       *
       * @param textureId The target texture ID.
       * @param text The watermark text to overlay.
       * @param enableTimestamp Whether to overlay the current timestamp.
       */
      virtual void SetWatermarkConfig(
        int64_t textureId,
        const std::string& text,
        bool enableTimestamp
      ) = 0;

      /**
       * @brief Sets the digital zoom parameters for the video stream.
       *
       * @param textureId The target texture ID.
       * @param zoom The zoom factor (1.0 = no zoom).
       * @param panX Horizontal pan offset (0.0 = center).
       * @param panY Vertical pan offset (0.0 = center).
       */
      virtual void SetDigitalZoom(
        int64_t textureId,
        double zoom,
        double panX,
        double panY
      ) = 0;

      /**
       * @brief Configures camera assist overlays for the video stream.
       *
       * @param textureId The target texture ID.
       * @param focusPeaking Whether to enable focus peaking overlay.
       * @param zebraStripes Whether to enable zebra stripes overlay.
       */
      virtual void SetCameraAssistOverlays(
        int64_t textureId,
        bool focusPeaking,
        bool zebraStripes
      ) = 0;

      /**
       * @brief Enables or disables night vision mode.
       *
       * @param textureId The target texture ID.
       * @param enable Whether to enable night vision mode.
       */
      virtual void SetNightVision(int64_t textureId, bool enable) = 0;

      /**
       * @brief Enables or disables chroma key (green screen) mode.
       *
       * @param textureId The target texture ID.
       * @param enable Whether to enable chroma key mode.
       */
      virtual void SetChromaKey(int64_t textureId, bool enable) = 0;

      /**
       * @brief Enables or disables fisheye correction.
       *
       * @param textureId The target texture ID.
       * @param enable Whether to enable fisheye correction.
       */
      virtual void SetFisheyeCorrection(int64_t textureId, bool enable) = 0;

      /**
       * @brief Sets the compositor layout mode.
       *
       * @param textureId The target texture ID.
       * @param layoutMode The layout mode identifier.
       */
      virtual void SetCompositorLayout(int64_t textureId, int layoutMode) = 0;

      /**
       * @brief Exports a V4L2 buffer as a DMA-BUF file descriptor.
       *
       * @param textureId The target texture ID.
       * @param bufferIndex The index of the buffer to export.
       *
       * @return A valid DMA-BUF file descriptor on success, -1 on failure.
       */
      virtual int ExportDmaBuf(int64_t textureId, uint32_t bufferIndex) = 0;

      /**
       * @brief Starts the built-in RTSP server on the given port and path.
       *
       * This method launches a built-in RTSP (Real-Time Streaming Protocol)
       * server that streams the camera feed to network clients. The server
       * handles multiple client connections concurrently.
       *
       * @param textureId The target texture ID to stream.
       * @param port The port number for the RTSP server (typically 554 or 8554).
       * @param path The RTSP stream path (e.g., "/live").
       *
       * @return true if the server started successfully, false otherwise.
       *
       * @throws CameraException if the server fails to start due to port
       *         conflicts or resource allocation errors.
       */
      virtual bool StartRtspServer(
        int64_t textureId,
        int port,
        const std::string& path
      ) = 0;

      /**
       * @brief Stops the built-in RTSP server.
       *
       * This method shuts down the active RTSP server for the specified
       * texture ID. All active client connections are terminated gracefully.
       *
       * @param textureId The target texture ID whose RTSP server to stop.
       *
       * @throws CameraException if the server fails to stop due to
       *         system-level errors.
       */
      virtual void StopRtspServer(int64_t textureId) = 0;

      /**
       * @brief Starts the built-in HTTP MJPEG server on the given port and path.
       *
       * This method launches a built-in HTTP server that streams the camera
       * feed as MJPEG (Motion JPEG) to web browser clients. MJPEG streaming
       * is widely supported by browsers and ideal for web-based viewing.
       *
       * @param textureId The target texture ID to stream.
       * @param port The port number for the HTTP server (typically 8080).
       * @param path The HTTP endpoint path (e.g., "/stream").
       *
       * @return true if the server started successfully, false otherwise.
       *
       * @throws CameraException if the server fails to start due to port
       *         conflicts or resource allocation errors.
       */
      virtual bool StartHttpMjpegServer(
        int64_t textureId,
        int port,
        const std::string& path
      ) = 0;

      /**
       * @brief Stops the built-in HTTP MJPEG server.
       *
       * This method shuts down the active HTTP MJPEG server for the specified
       * texture ID. All active client connections are terminated gracefully.
       *
       * @param textureId The target texture ID whose MJPEG server to stop.
       *
       * @throws CameraException if the server fails to stop due to
       *         system-level errors.
       */
      virtual void StopHttpMjpegServer(int64_t textureId) = 0;
  };
} // namespace XCamera::Domain::Repositories

#endif // XCAMERA_DOMAIN_REPOSITORIES_STREAM_REPOSITORY_H_
