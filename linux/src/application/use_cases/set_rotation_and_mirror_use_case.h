// linux/src/application/use_cases/set_rotation_and_mirror_use_case.h

#ifndef XCAMERA_APPLICATION_USE_CASES_SET_ROTATION_AND_MIRROR_USE_CASE_H_
#define XCAMERA_APPLICATION_USE_CASES_SET_ROTATION_AND_MIRROR_USE_CASE_H_

#include <cstdint>
#include <memory>
#include <utility>

#include "../../../src/domain/repositories/stream_repository.h"

namespace XCamera::Application::UseCases {
  /**
   * @brief Use case for configuring frame rotation and horizontal mirroring.
   *
   * This use case modifies the orientation parameters for the active texture stream.
   * Rotation is applied in degrees, and mirroring flips the image horizontally.
   */
  class SetRotationAndMirrorUseCase {
    public:
      /**
       * @brief Constructs a SetRotationAndMirrorUseCase instance.
       *
       * @param repository Shared pointer to the stream repository implementation.
       *                   Must not be null.
       */
      explicit SetRotationAndMirrorUseCase(
        std::shared_ptr<Domain::Repositories::StreamRepository> repository
      ) : repository_(std::move(repository)) {}

      /**
       * @brief Executes the rotation and mirror configuration request.
       *
       * @param textureId The target texture ID.
       * @param rotation Rotation in degrees (0, 90, 180, or 270).
       * @param mirror True to enable horizontal mirroring, false to disable.
       */
      void Execute(int64_t textureId, int rotation, bool mirror) {
        repository_->SetRotationAndMirror(textureId, rotation, mirror);
      }

    private:
      std::shared_ptr<Domain::Repositories::StreamRepository> repository_;
  };
} // namespace XCamera::Application::UseCases

#endif // XCAMERA_APPLICATION_USE_CASES_SET_ROTATION_AND_MIRROR_USE_CASE_H_
