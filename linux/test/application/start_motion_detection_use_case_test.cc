// linux/test/application/start_motion_detection_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <functional>

#include "mock_repositories.h"
#include "../../src/application/use_cases/start_motion_detection_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::_;

TEST(StartMotionDetectionUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  std::function<void(double)> callback = [](double score) {};
  EXPECT_CALL(*mock_repo, StartMotionDetection(12345, 25, _)).Times(1);

  StartMotionDetectionUseCase use_case(mock_repo);
  use_case.Execute(12345, 25, callback);
}

} // namespace test
} // namespace xcamera
