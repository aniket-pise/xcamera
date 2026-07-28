// linux/test/application/get_supported_formats_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <vector>

#include "mock_repositories.h"
#include "../../src/application/use_cases/get_supported_formats_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(GetSupportedFormatsUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  std::vector<VideoFormat> mock_formats = {
      {V4L2_PIX_FMT_YUYV, "YUYV 4:2:2", 640, 480, {30.0, 15.0}}};

  EXPECT_CALL(*mock_repo, GetSupportedFormats("/dev/video0"))
      .WillOnce(Return(mock_formats));

  GetSupportedFormatsUseCase use_case(mock_repo);
  auto result = use_case.Execute("/dev/video0");

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].pixel_format, V4L2_PIX_FMT_YUYV);
  EXPECT_EQ(result[0].pixel_format_name, "YUYV 4:2:2");
  EXPECT_EQ(result[0].width, 640);
  EXPECT_EQ(result[0].height, 480);
  ASSERT_EQ(result[0].fps_list.size(), 2);
  EXPECT_DOUBLE_EQ(result[0].fps_list[0], 30.0);
  EXPECT_DOUBLE_EQ(result[0].fps_list[1], 15.0);
}

} // namespace test
} // namespace xcamera
