// linux/src/domain/entities/camera_description.h

#ifndef XCAMERA_DOMAIN_ENTITIES_CAMERA_DESCRIPTION_H_
#define XCAMERA_DOMAIN_ENTITIES_CAMERA_DESCRIPTION_H_

#include <cstdint>
#include <string>

namespace XCamera::Domain::Entities {
  /**
   * @brief Represents a physical video capture device connected to the host system.
   *
   * This structure encapsulates all hardware-level information about a video
   * capture device, including its system path, driver details, and capability
   * bitmasks. It serves as the foundational description used by the camera
   * system to identify and configure capture sessions.
   */
  struct CameraDescription {
    /**
     * @brief Zero-based index identifying the camera in the system's device list.
     *
     * This index is typically assigned by the operating system during device
     * enumeration and may not be stable across system reboots or device
     * reconnections.
     */
    int index;

    /**
     * @brief Absolute system file path representing the device node.
     *
     * On Linux systems, this follows the pattern `/dev/video[0-9]+`. This path
     * is used by the underlying platform APIs to open and interact with the
     * camera hardware.
     */
    std::string node;

    /**
     * @brief Human-readable name of the camera device.
     *
     * This name is typically provided by the device firmware or driver and may
     * include model information (e.g., "Logitech Webcam C920").
     */
    std::string name;

    /**
     * @brief Name of the kernel driver module managing this camera device.
     *
     * Examples include "uvcvideo" for USB Video Class cameras or vendor-specific
     * drivers for embedded camera modules.
     */
    std::string driver;

    /**
     * @brief Version string of the device driver.
     *
     * The format of this string is driver-specific and may follow semantic
     * versioning or kernel-specific versioning schemes.
     */
    std::string driver_version;

    /**
     * @brief Raw bitmask representing driver-level capabilities.
     *
     * This bitmask contains the unparsed capability flags as reported by the
     * driver interface. The flags correspond to V4L2_CAP_* constants defined
     * in the Linux kernel headers.
     */
    uint32_t driver_capabilities;

    /**
     * @brief Raw bitmask representing physical device-level capabilities.
     *
     * This bitmask contains the unparsed capability flags reported by the
     * physical hardware. These may differ from driver capabilities when the
     * driver filters or limits hardware features.
     */
    uint32_t device_capabilities;

    /**
     * @brief System bus location information for the device.
     *
     * This string provides hardware identification details such as the USB bus
     * and port address (e.g., "usb-0000:00:14.0-1.2"). This information is
     * useful for distinguishing between multiple identical camera devices
     * connected to the system.
     */
    std::string bus_info;
  };
} // namespace XCamera::Domain::Entities

#endif // XCAMERA_DOMAIN_ENTITIES_CAMERA_DESCRIPTION_H_