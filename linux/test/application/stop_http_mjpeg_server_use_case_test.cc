// linux/test/application/stop_http_mjpeg_server_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "../../src/application/use_cases/stop_http_mjpeg_server_use_case.h"

#include "mock_repositories.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(StopHttpMjpegServerUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StopHttpMjpegServer(12345)).Times(1);

  StopHttpMjpegServerUseCase use_case(mock_repo);
  use_case.Execute(12345);
}

} // namespace test
} // namespace xcamera
