// linux/src/data/drivers/udev/udev_driver.cc

#include <climits>
#include <cstdlib>
#include <libudev.h>

#include "udev_driver.h"

namespace XCamera::Data::Drivers::Udev {
  /**
   * @brief Enumerates all V4L2 video devices on the system using libudev.
   *
   * This method scans the system for devices in the "video4linux" subsystem,
   * collecting information about each camera device including its device node,
   * index, and initialization status.
   *
   * @param devices Reference to a vector that will be populated with
   *                UdevCameraDevice objects for each detected device.
   *
   * @return Status::Success if enumeration completed successfully,
   *         Status::UdevInitFailed if udev context or enumeration could
   *         not be initialized.
   */
  UdevDriver::Status UdevDriver::EnumerateDevices(std::vector<UdevCameraDevice>& devices) {
    // Create a new udev context for device enumeration.
    udev* udev_ctx = udev_new();
    if (!udev_ctx) {
      return Status::UdevInitFailed;
    }

    // Create a udev enumeration object to list devices.
    udev_enumerate* enumerate = udev_enumerate_new(udev_ctx);
    if (!enumerate) {
      udev_unref(udev_ctx);
      return Status::UdevInitFailed;
    }

    // Filter enumeration to only include video4linux devices.
    udev_enumerate_add_match_subsystem(enumerate, "video4linux");
    udev_enumerate_scan_devices(enumerate);

    // Retrieve the list of enumerated devices.
    udev_list_entry* list_entry = nullptr;
    udev_list_entry* first_entry = udev_enumerate_get_list_entry(enumerate);

    // Iterate through each device in the enumeration list.
    udev_list_entry_foreach(list_entry, first_entry) {
      const char* syspath = udev_list_entry_get_name(list_entry);
      if (!syspath) {
        continue;
      }

      // Create a udev device object from the system path.
      udev_device* dev = udev_device_new_from_syspath(udev_ctx, syspath);
      if (!dev) {
        continue;
      }

      // Extract device information from the udev device object.
      const char* device_node = udev_device_get_devnode(dev);
      const char* device_index = udev_device_get_sysnum(dev);
      int is_initialized = udev_device_get_is_initialized(dev);

      // Validate that the device has all required information.
      if (device_node && device_index && is_initialized) {
        // Parse the device index from string to integer.
        char* endptr = nullptr;
        long parsed_index = std::strtol(device_index, &endptr, 10);

        // Validate the parsed index is within valid range.
        if (endptr != device_index && *endptr == '\0' && parsed_index >= 0 && parsed_index <= INT_MAX) {
          UdevCameraDevice camera;
          camera.index = static_cast<int>(parsed_index);
          camera.node = device_node;
          camera.is_initialized = static_cast<bool>(is_initialized);
          devices.push_back(camera);
        }
      }

      // Release the udev device object.
      udev_device_unref(dev);
    }

    // Clean up udev enumeration and context resources.
    udev_enumerate_unref(enumerate);
    udev_unref(udev_ctx);

    return Status::Success;
  }
} // namespace XCamera::Data::Drivers::Udev