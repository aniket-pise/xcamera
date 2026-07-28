// linux/src/application/use_cases/export_dma_buf_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_EXPORT_DMA_BUF_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_EXPORT_DMA_BUF_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for exporting V4L2 buffer file descriptor (DMA-BUF) for external zero-copy sharing.
   *
   * This use case exports a file descriptor that refers to the raw camera memory buffer.
   */
  class ExportDmaBufUseCase {
    public:
      /**
       * @brief Constructs an ExportDmaBufUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit ExportDmaBufUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the DMA-BUF export request.
       *
       * @param textureId The target texture ID.
       * @param bufferIndex V4L2 queue index of the buffer to export.
       * @return Exported file descriptor >= 0, or -1 on failure.
       */
      int Execute(int64_t textureId, uint32_t bufferIndex) {
        return repository_->ExportDmaBuf(textureId, bufferIndex);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_EXPORT_DMA_BUF_USE_CASE_H_
