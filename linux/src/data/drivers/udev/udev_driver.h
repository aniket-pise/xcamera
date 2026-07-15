// linux/src/data/drivers/udev/udev_driver.h

#ifndef XCAMERA_DATA_DRIVERS_UDEV_UDEV_DRIVER_H_
#define XCAMERA_DATA_DRIVERS_UDEV_UDEV_DRIVER_H_

#include <string>
#include <vector>

namespace XCamera::Data::Drivers::Udev {
  /**
   * @brief Represents a camera device discovered through udev enumeration.
   *
   * This structure holds the essential information about a V4L2 camera
   * device as reported by the udev subsystem.
   */
  struct UdevCameraDevice {
    /**
     * @brief The device index number (e.g., "0" in "/dev/video0").
     *
     * This index is extracted from the device's sysnum and identifies
     * the device number within the video subsystem.
     */
    int index;

    /**
     * @brief The device node path (e.g., "/dev/video0").
     *
     * This is the filesystem path used to open and interact with the
     * camera device through V4L2 system calls.
     */
    std::string node;

    /**
     * @brief Indicates whether the device has been fully initialized
     *        by the kernel.
     *
     * A device may be discovered but not yet ready for use if initialization
     * is still in progress. Only initialized devices should be used for
     * camera operations.
     */
    bool is_initialized;
  };

  /**
   * @brief Driver class for enumerating and discovering V4L2 camera devices
   *        using libudev.
   *
   * This class provides low-level device discovery functionality by
   * interacting with the Linux udev subsystem. It enumerates all devices
   * in the "video4linux" subsystem and returns their basic information.
   */
  class UdevDriver {
    public:
      /**
       * @brief Status codes returned by udev driver operations.
       */
      enum class Status {
        Success = 0,          ///< Operation completed successfully.
        InvalidArguments = 1, ///< Invalid arguments provided to the function.
        UdevInitFailed = 2,   ///< Failed to initialize udev context.
      };

      /**
       * @brief Enumerates all V4L2 video devices on the system.
       *
       * This method scans the system for devices in the "video4linux"
       * subsystem, collecting information about each camera device.
       *
       * @param devices Reference to a vector that will be populated with
       *                UdevCameraDevice objects for each detected device.
       *
       * @return Status::Success on successful enumeration,
       *         Status::UdevInitFailed if udev initialization fails.
       */
      static Status EnumerateDevices(std::vector<UdevCameraDevice>& devices);
  };
} // namespace XCamera::Data::Drivers::Udev

#endif // XCAMERA_DATA_DRIVERS_UDEV_UDEV_DRIVER_H_