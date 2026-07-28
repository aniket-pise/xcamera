// linux/test/data/drivers/v4l2_driver_test.cc

#include <fcntl.h>
#include <gtest/gtest.h>
#include <linux/videodev2.h>
#include <unistd.h>
#include <vector>

#include "../../../src/data/drivers/v4l2/v4l2_driver.h"

namespace xcamera {
namespace test {

TEST(V4L2DriverTest, HandleInvalidInputs) {
  using XCamera::Data::Drivers::V4L2::V4L2Driver;

  // 1. Opening non-existent file should fail
  int fd = V4L2Driver::Open("/dev/non_existent_device_node_path");
  EXPECT_LT(fd, 0);

  // 2. Querying capabilities on invalid file descriptor should fail
  v4l2_capability cap{};
  EXPECT_EQ(V4L2Driver::GetCapabilities(-1, &cap),
            V4L2Driver::Status::InvalidArguments);
  EXPECT_EQ(V4L2Driver::GetCapabilities(-1, nullptr),
            V4L2Driver::Status::InvalidArguments);

  // Querying on a non-V4L2 file descriptor should fail with
  // QueryCapabilityFailed
  int null_fd = open("/dev/null", O_RDONLY);
  if (null_fd >= 0) {
    EXPECT_EQ(V4L2Driver::GetCapabilities(null_fd, &cap),
              V4L2Driver::Status::QueryCapabilityFailed);
    close(null_fd);
  }

  // 3. Enumerating formats on non-existent node should fail
  std::vector<XCamera::Data::Drivers::V4L2::V4L2FormatDescription> formats;
  EXPECT_EQ(V4L2Driver::EnumerateFormats("/dev/non_existent_device_node_path",
                                         formats),
            V4L2Driver::Status::DeviceOpenFailed);

  // 4. Enumerating frame sizes on non-existent node should fail
  std::vector<v4l2_frmsizeenum> sizes;
  EXPECT_EQ(V4L2Driver::EnumerateFrameSizes(
                "/dev/non_existent_device_node_path", V4L2_PIX_FMT_YUYV, sizes),
            V4L2Driver::Status::DeviceOpenFailed);

  // 5. Enumerating frame intervals on non-existent node should fail
  std::vector<v4l2_frmivalenum> intervals;
  EXPECT_EQ(V4L2Driver::EnumerateFrameIntervals(
                "/dev/non_existent_device_node_path", V4L2_PIX_FMT_YUYV, 640,
                480, intervals),
            V4L2Driver::Status::DeviceOpenFailed);
}

} // namespace test
} // namespace xcamera
