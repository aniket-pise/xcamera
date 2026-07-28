// linux/test/application/export_dma_buf_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/export_dma_buf_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::Return;

TEST(ExportDmaBufUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, ExportDmaBuf(12345, 2)).WillOnce(Return(42));

  ExportDmaBufUseCase use_case(mock_repo);
  EXPECT_EQ(use_case.Execute(12345, 2), 42);
}

} // namespace test
} // namespace xcamera
