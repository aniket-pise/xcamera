// linux/test/application/start_virtual_camera_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <string>

#include "mock_repositories.h"
#include "../../src/application/use_cases/start_virtual_camera_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(StartVirtualCameraUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StartVirtualCamera(12345, "/dev/video2")).WillOnce(Return(true));

  StartVirtualCameraUseCase use_case(mock_repo);
  EXPECT_TRUE(use_case.Execute(12345, "/dev/video2"));
}

} // namespace test
} // namespace xcamera
