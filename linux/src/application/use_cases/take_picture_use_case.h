// linux/src/application/use_cases/take_picture_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_TAKE_PICTURE_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_TAKE_PICTURE_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for capturing a still snapshot frame from the active
   *        camera stream.
   *
   * This use case captures the current frame from the video stream and
   * returns it as raw RGBA pixel data. The capture operation synchronizes
   * with the texture mutex to ensure a consistent frame is captured.
   *
   * The resulting image data can be encoded to various formats (PNG, JPEG)
   * by the caller as needed.
   */
  class TakePictureUseCase {
    public:
      /**
       * @brief Constructs a TakePictureUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit TakePictureUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the snapshot photo capture.
       *
       * This method captures the current frame from the video stream associated
       * with the specified texture ID and returns the raw RGBA pixel data.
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
       *         no active stream, encoding errors, or memory allocation issues.
       */
      bool Execute(
        int64_t textureId,
        uint8_t** outBuffer,
        uint32_t* outWidth,
        uint32_t* outHeight
      ) {
        return repository_->TakePicture(
          textureId,
          outBuffer,
          outWidth,
          outHeight
        );
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_TAKE_PICTURE_USE_CASE_H_