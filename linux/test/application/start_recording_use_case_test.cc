// linux/test/application/start_recording_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/start_recording_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(StartRecordingUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StartRecording(12345, true))
      .WillOnce(Return(true));

  StartRecordingUseCase use_case(mock_repo);
  EXPECT_TRUE(use_case.Execute(12345, true));
}

} // namespace test
} // namespace xcamera
