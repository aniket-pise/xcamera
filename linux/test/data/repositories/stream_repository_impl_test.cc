// linux/test/data/repositories/stream_repository_impl_test.cc

#include <gtest/gtest.h>
#include <linux/videodev2.h>
#include <vector>

#include "../../../src/data/repositories/stream_repository_impl.h"

namespace xcamera {
namespace test {

TEST(StreamRepositoryImplTest, HandleInvalidInputs) {
  using XCamera::Data::Repositories::StreamRepositoryImpl;

  StreamRepositoryImpl repo;

  // 1. Starting streaming with invalid path should return false
  bool success = repo.StartStreaming("/dev/non_existent_device_node_path", 640,
                                     480, V4L2_PIX_FMT_YUYV, nullptr, nullptr);
  EXPECT_FALSE(success);

  // 2. Grabbing photo on unregistered texture ID should return false
  uint8_t *buf = nullptr;
  uint32_t w = 0, h = 0;
  EXPECT_FALSE(repo.TakePicture(999999, &buf, &w, &h));

  // 3. Stopping stream on unregistered texture ID should not crash
  repo.StopStreaming(999999);

  // 4. Starting recording on unregistered texture ID should return false
  EXPECT_FALSE(repo.StartRecording(999999, true));
  EXPECT_FALSE(repo.StartRecording(999999, false));

  // 5. Stopping recording on unregistered texture ID should not crash
  repo.StopRecording(999999);

  // 6. Pausing recording on unregistered texture ID should not crash
  repo.PauseRecording(999999);

  // 7. Resuming recording on unregistered texture ID should not crash
  repo.ResumeRecording(999999);
}

} // namespace test
} // namespace xcamera
