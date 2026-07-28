// linux/test/application/save_pre_roll_video_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <string>

#include "mock_repositories.h"
#include "../../src/application/use_cases/save_pre_roll_video_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(SavePreRollVideoUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SavePreRollVideo(12345, "/tmp/out.mp4", 15))
      .WillOnce(Return("/tmp/out.mp4"));

  SavePreRollVideoUseCase use_case(mock_repo);
  EXPECT_EQ(use_case.Execute(12345, "/tmp/out.mp4", 15), "/tmp/out.mp4");
}

} // namespace test
} // namespace xcamera
