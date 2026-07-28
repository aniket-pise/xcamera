// linux/test/application/set_camera_assist_overlays_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_camera_assist_overlays_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetCameraAssistOverlaysUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetCameraAssistOverlays(12345, true, false)).Times(1);

  SetCameraAssistOverlaysUseCase use_case(mock_repo);
  use_case.Execute(12345, true, false);
}

} // namespace test
} // namespace xcamera
