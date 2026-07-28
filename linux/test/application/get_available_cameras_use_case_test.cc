// linux/test/application/get_available_cameras_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <vector>

#include "mock_repositories.h"
#include "../../src/application/use_cases/get_available_cameras_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(GetAvailableCamerasUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  std::vector<CameraDescription> mock_cameras = {
      {0, "/dev/video0", "Integrated Camera", "uvcvideo", "6.1.0", 0x84200001,
       0x04200001, "usb-0000:00:14.0-6"}};

  EXPECT_CALL(*mock_repo, GetAvailableCameras()).WillOnce(Return(mock_cameras));

  GetAvailableCamerasUseCase use_case(mock_repo);
  auto result = use_case.Execute();

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].index, 0);
  EXPECT_EQ(result[0].node, "/dev/video0");
  EXPECT_EQ(result[0].name, "Integrated Camera");
  EXPECT_EQ(result[0].driver, "uvcvideo");
  EXPECT_EQ(result[0].driver_version, "6.1.0");
  EXPECT_EQ(result[0].driver_capabilities, 0x84200001);
  EXPECT_EQ(result[0].device_capabilities, 0x04200001);
  EXPECT_EQ(result[0].bus_info, "usb-0000:00:14.0-6");
}

} // namespace test
} // namespace xcamera
