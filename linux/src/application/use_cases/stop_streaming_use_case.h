// linux/src/application/use_cases/stop_streaming_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_STOP_STREAMING_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_STOP_STREAMING_USE_CASE_H_

#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
	/**
	 * @brief Use case for stopping the active video streaming background capture loop.
	 *
	 * This use case halts the video capture stream associated with the specified
	 * texture ID. It stops the frame-copying thread and closes device streaming
	 * interfaces, but preserves the texture allocation so streaming can be
	 * resumed later.
	 *
	 * Unlike disposal operations, this does not release the texture resources,
	 * allowing the stream to be restarted without reinitializing the camera.
	 */
	class StopStreamingUseCase {
		public:
			/**
			 * @brief Constructs a StopStreamingUseCase instance.
			 *
			 * @param repository Shared pointer to the stream repository implementation.
			 *                   Must not be null.
			 */
			explicit StopStreamingUseCase(
				std::shared_ptr<Domain::Repositories::StreamRepository> repository
			) : repository_(std::move(repository)) {}

			/**
			 * @brief Executes the stop streaming command.
			 *
			 * This method halts the video capture stream associated with the
			 * specified texture ID. The background capture thread is terminated
			 * and device streaming interfaces are closed.
			 *
			 * @param textureId The target texture descriptor to stop streaming.
			 *
			 * @throws CameraException if the stop operation fails due to invalid
			 *         texture ID, no active stream to stop, or system-level errors.
			 */
			void Execute(int64_t textureId) {
				repository_->StopStreaming(textureId);
			}

		private:
			std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
	};
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_STOP_STREAMING_USE_CASE_H_