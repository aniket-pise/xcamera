// linux/test/application/pause_preview_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/pause_preview_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(PausePreviewUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, PausePreview(12345)).Times(1);

  PausePreviewUseCase use_case(mock_repo);
  use_case.Execute(12345);
}

} // namespace test
} // namespace xcamera
