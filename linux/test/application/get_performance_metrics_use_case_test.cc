// linux/test/application/get_performance_metrics_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/get_performance_metrics_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(GetPerformanceMetricsUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  double fps = 0.0, latency = 0.0;
  uint32_t dropped = 0;
  EXPECT_CALL(*mock_repo, GetPerformanceMetrics(12345, &fps, &latency, &dropped))
      .WillOnce(testing::DoAll(
          testing::SetArgPointee<1>(30.0),
          testing::SetArgPointee<2>(16.6),
          testing::SetArgPointee<3>(5),
          Return(true)));

  GetPerformanceMetricsUseCase use_case(mock_repo);
  EXPECT_TRUE(use_case.Execute(12345, &fps, &latency, &dropped));
  EXPECT_DOUBLE_EQ(fps, 30.0);
  EXPECT_DOUBLE_EQ(latency, 16.6);
  EXPECT_EQ(dropped, 5);
}

} // namespace test
} // namespace xcamera
