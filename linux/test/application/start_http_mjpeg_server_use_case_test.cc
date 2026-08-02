// linux/test/application/start_http_mjpeg_server_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "../../src/application/use_cases/start_http_mjpeg_server_use_case.h"

#include "mock_repositories.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(StartHttpMjpegServerUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StartHttpMjpegServer(12345, 8080, "/stream"))
      .WillOnce(testing::Return(true));

  StartHttpMjpegServerUseCase use_case(mock_repo);
  bool success = use_case.Execute(12345, 8080, "/stream");
  EXPECT_TRUE(success);
}

} // namespace test
} // namespace xcamera
