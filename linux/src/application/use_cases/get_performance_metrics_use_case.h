// linux/src/application/use_cases/get_performance_metrics_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_GET_PERFORMANCE_METRICS_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_GET_PERFORMANCE_METRICS_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for retrieving performance statistics for the active stream.
   *
   * This use case queries the active stream repository for the current FPS,
   * frame processing latency in milliseconds, and total dropped frames count.
   */
  class GetPerformanceMetricsUseCase {
    public:
      /**
       * @brief Constructs a GetPerformanceMetricsUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit GetPerformanceMetricsUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the performance metrics retrieval request.
       *
       * @param textureId The target texture ID.
       * @param outFps Output pointer to copy current FPS value.
       * @param outLatencyMs Output pointer to copy frame processing latency in ms.
       * @param outDropped Output pointer to copy total dropped frames count.
       * @return True if metrics were successfully read, false otherwise.
       */
      bool Execute(
        int64_t textureId,
        double* outFps,
        double* outLatencyMs,
        uint32_t* outDropped
      ) {
        return repository_->GetPerformanceMetrics(textureId, outFps, outLatencyMs, outDropped);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_GET_PERFORMANCE_METRICS_USE_CASE_H_
