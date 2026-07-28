// linux/test/application/stop_recording_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>
#include <string>

#include "mock_repositories.h"
#include "../../src/application/use_cases/stop_recording_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(StopRecordingUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StopRecording(12345))
      .WillOnce(Return("/tmp/test.mp4"));

  StopRecordingUseCase use_case(mock_repo);
  EXPECT_EQ(use_case.Execute(12345), "/tmp/test.mp4");
}

} // namespace test
} // namespace xcamera
