// linux/test/application/take_picture_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/take_picture_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;
using ::testing::_;
using ::testing::Return;

TEST(TakePictureUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, TakePicture(12345, _, _, _)).WillOnce(Return(true));

  TakePictureUseCase use_case(mock_repo);
  uint8_t *buf = nullptr;
  uint32_t w = 0, h = 0;
  EXPECT_TRUE(use_case.Execute(12345, &buf, &w, &h));
}

} // namespace test
} // namespace xcamera
