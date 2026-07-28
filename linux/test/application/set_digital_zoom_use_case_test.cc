// linux/test/application/set_digital_zoom_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_digital_zoom_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetDigitalZoomUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetDigitalZoom(12345, 2.0, 0.5, -0.5)).Times(1);

  SetDigitalZoomUseCase use_case(mock_repo);
  use_case.Execute(12345, 2.0, 0.5, -0.5);
}

} // namespace test
} // namespace xcamera
