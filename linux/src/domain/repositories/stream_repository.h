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
       * each captured video frame, delivering raw image data in RGBA format.
       *
       * The image stream is independent of the preview texture, allowing
       * simultaneous preview rendering and raw frame processing. This is
       * useful for applications that need to process frames for computer
       * vision, image analysis, or custom encoding.
       *
       * @param textureId The target texture ID to start image stream for.
       * @param callback Callback function invoked on every new frame.
       *                 Receives RGBA pixel data, width, and height.
       *                 The callback is invoked from a background thread
       *                 and should return quickly to avoid blocking the
       *                 capture loop.
       *
       * @throws CameraException if the operation fails due to invalid
       *         texture ID, device disconnection, or system-level errors.
       */
      virtual void StartImageStream(
        int64_t textureId,
        std::function<void(const uint8_t* bytes, uint32_t width, uint32_t height)> callback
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
       * using the H.264 codec.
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
  };
} // namespace XCamera::Domain::Repositories

#endif // XCAMERA_DOMAIN_REPOSITORIES_STREAM_REPOSITORY_H_