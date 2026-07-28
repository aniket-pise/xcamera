// linux/test/application/start_streaming_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/start_streaming_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::_;
using ::testing::Return;

TEST(StartStreamingUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo,
              StartStreaming("/dev/video0", 640, 480, V4L2_PIX_FMT_YUYV, _, _))
      .WillOnce(Return(true));

  StartStreamingUseCase use_case(mock_repo);
  EXPECT_TRUE(use_case.Execute("/dev/video0", 640, 480, V4L2_PIX_FMT_YUYV,
                               nullptr, nullptr));
}

} // namespace test
} // namespace xcamera
