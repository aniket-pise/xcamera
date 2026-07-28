// linux/test/application/set_watermark_config_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <string>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_watermark_config_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetWatermarkConfigUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetWatermarkConfig(12345, "test", true)).Times(1);

  SetWatermarkConfigUseCase use_case(mock_repo);
  use_case.Execute(12345, "test", true);
}

} // namespace test
} // namespace xcamera
