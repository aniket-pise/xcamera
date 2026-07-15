// linux/test/data/repositories/camera_repository_impl_test.cc

#include <gtest/gtest.h>
#include <linux/videodev2.h>
#include <vector>

#include "../../../src/data/repositories/camera_repository_impl.h"

namespace xcamera {
namespace test {

TEST(CameraRepositoryImplTest, HandleInvalidInputs) {
  using XCamera::Data::Repositories::CameraRepositoryImpl;

  CameraRepositoryImpl repo;

  // 1. Querying supported formats on invalid node should return empty list
  auto formats = repo.GetSupportedFormats("/dev/non_existent_device_node_path");
  EXPECT_TRUE(formats.empty());

  // 2. Enumerating sizes on invalid node should return empty list
  auto sizes = repo.EnumerateFrameSizes("/dev/non_existent_device_node_path",
                                        V4L2_PIX_FMT_YUYV);
  EXPECT_TRUE(sizes.empty());

  // 3. Enumerating intervals on invalid node should return empty list
  auto intervals = repo.EnumerateFrameIntervals(
      "/dev/non_existent_device_node_path", V4L2_PIX_FMT_YUYV, 640, 480);
  EXPECT_TRUE(intervals.empty());
}

} // namespace test
} // namespace xcamera
