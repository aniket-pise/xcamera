// linux/test/application/set_rotation_and_mirror_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_rotation_and_mirror_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetRotationAndMirrorUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetRotationAndMirror(12345, 90, true)).Times(1);

  SetRotationAndMirrorUseCase use_case(mock_repo);
  use_case.Execute(12345, 90, true);
}

} // namespace test
} // namespace xcamera
