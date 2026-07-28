// linux/test/application/enumerate_frame_intervals_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <vector>

#include "mock_repositories.h"
#include "../../src/application/use_cases/enumerate_frame_intervals_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(EnumerateFrameIntervalsUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  v4l2_frmivalenum ival1{};
  ival1.index = 0;
  ival1.pixel_format = V4L2_PIX_FMT_YUYV;
  ival1.width = 640;
  ival1.height = 480;
  ival1.type = V4L2_FRMIVAL_TYPE_DISCRETE;
  ival1.discrete.numerator = 1;
  ival1.discrete.denominator = 30;

  std::vector<v4l2_frmivalenum> mock_intervals = {ival1};

  EXPECT_CALL(*mock_repo, EnumerateFrameIntervals("/dev/video0",
                                                  V4L2_PIX_FMT_YUYV, 640, 480))
      .WillOnce(Return(mock_intervals));

  EnumerateFrameIntervalsUseCase use_case(mock_repo);
  auto result = use_case.Execute("/dev/video0", V4L2_PIX_FMT_YUYV, 640, 480);

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].discrete.numerator, 1);
  EXPECT_EQ(result[0].discrete.denominator, 30);
}

} // namespace test
} // namespace xcamera
