// linux/test/application/set_night_vision_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_night_vision_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetNightVisionUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetNightVision(12345, true)).Times(1);

  SetNightVisionUseCase use_case(mock_repo);
  use_case.Execute(12345, true);
}

} // namespace test
} // namespace xcamera
