// linux/test/application/set_fisheye_correction_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_fisheye_correction_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetFisheyeCorrectionUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetFisheyeCorrection(12345, true)).Times(1);

  SetFisheyeCorrectionUseCase use_case(mock_repo);
  use_case.Execute(12345, true);
}

} // namespace test
} // namespace xcamera
