// linux/test/application/resume_recording_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/resume_recording_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(ResumeRecordingUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, ResumeRecording(12345)).Times(1);

  ResumeRecordingUseCase use_case(mock_repo);
  use_case.Execute(12345);
}

} // namespace test
} // namespace xcamera
