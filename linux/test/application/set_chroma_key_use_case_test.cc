// linux/test/application/set_chroma_key_use_case_test.cc

#include <gtest/gtest.h>
#include <memory>

#include "mock_repositories.h"
#include "../../src/application/use_cases/set_chroma_key_use_case.h"

namespace xcamera {
namespace test {

using namespace XCamera::Application::UseCases;

TEST(SetChromaKeyUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, SetChromaKey(12345, true)).Times(1);

  SetChromaKeyUseCase use_case(mock_repo);
  use_case.Execute(12345, true);
}

} // namespace test
} // namespace xcamera
