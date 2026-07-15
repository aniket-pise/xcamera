// linux/test/data/drivers/udev_driver_test.cc

#include <gtest/gtest.h>
#include <vector>

#include "../../../src/data/drivers/udev/udev_driver.h"

namespace xcamera {
namespace test {

using XCamera::Data::Drivers::Udev::UdevCameraDevice;
using XCamera::Data::Drivers::Udev::UdevDriver;

TEST(UdevDriverTest, EnumerateDevicesRunsSuccessfully) {
  std::vector<UdevCameraDevice> devices;
  UdevDriver::Status status = UdevDriver::EnumerateDevices(devices);

  // It should successfully run and interact with the local udev system context
  EXPECT_EQ(status, UdevDriver::Status::Success);
}

} // namespace test
} // namespace xcamera
