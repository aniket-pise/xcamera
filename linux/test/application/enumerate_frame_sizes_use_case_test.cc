// linux/test/application/enumerate_frame_sizes_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <vector>

#include "mock_repositories.h"
#include "../../src/application/use_cases/enumerate_frame_sizes_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(EnumerateFrameSizesUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  v4l2_frmsizeenum sz1{};
  sz1.index = 0;
  sz1.pixel_format = V4L2_PIX_FMT_YUYV;
  sz1.type = V4L2_FRMSIZE_TYPE_DISCRETE;
  sz1.discrete.width = 640;
  sz1.discrete.height = 480;

  std::vector<v4l2_frmsizeenum> mock_sizes = {sz1};

  EXPECT_CALL(*mock_repo, EnumerateFrameSizes("/dev/video0", V4L2_PIX_FMT_YUYV))
      .WillOnce(Return(mock_sizes));

  EnumerateFrameSizesUseCase use_case(mock_repo);
  auto result = use_case.Execute("/dev/video0", V4L2_PIX_FMT_YUYV);

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].discrete.width, 640);
  EXPECT_EQ(result[0].discrete.height, 480);
}

} // namespace test
} // namespace xcamera
