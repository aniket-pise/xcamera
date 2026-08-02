// linux/test/application/start_rtsp_server_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "../../src/application/use_cases/start_rtsp_server_use_case.h"

#include "mock_repositories.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(StartRtspServerUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StartRtspServer(12345, 8554, "/live"))
      .WillOnce(testing::Return(true));

  StartRtspServerUseCase use_case(mock_repo);
  bool success = use_case.Execute(12345, 8554, "/live");
  EXPECT_TRUE(success);
}

} // namespace test
} // namespace xcamera
