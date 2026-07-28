// linux/src/data/drivers/udev/udev_listener.h

#ifndef XCAMERA_DATA_DRIVERS_UDEV_UDEV_LISTENER_H_
#define XCAMERA_DATA_DRIVERS_UDEV_UDEV_LISTENER_H_

#include <atomic>
#include <functional>
#include <string>
#include <thread>

namespace XCamera::Data::Drivers::Udev {
  /**
   * @brief Listens for Linux udev Netlink events for video4linux devices.
   *
   * This class monitors the Linux udev subsystem for device events such as
   * insertion and removal of video4linux devices (e.g., webcams, capture cards).
   *
   * The listener runs in a background thread and invokes a user-provided
   * callback when a device event occurs, providing the action type and
   * device node path.
   *
   * Typical use cases:
   * - Detecting camera hotplug events
   * - Automatically updating the device list when cameras are connected/disconnected
   * - Implementing dynamic camera discovery in applications
   */
  class UdevListener {
    public:
      /**
       * @brief Callback type for udev device events.
       *
       * @param action The event action (e.g., "add", "remove", "change").
       * @param deviceNode The system file path of the device (e.g., "/dev/video0").
       */
      using EventCallback = std::function<void(const std::string& action, const std::string& deviceNode)>;

      /**
       * @brief Constructs a UdevListener instance.
       */
      UdevListener();

      /**
       * @brief Destructor.
       *
       * Automatically stops the background monitoring thread and
       * releases associated resources.
       */
      ~UdevListener();

      /**
       * @brief Starts background netlink monitoring for video4linux devices.
       *
       * This method launches a background thread that listens for udev
       * events and invokes the provided callback when device events occur.
       *
       * @param callback Function invoked when a device event occurs.
       *                 Receives the action type and device node path.
       *
       * @return true if monitoring started successfully, false otherwise.
       */
      bool Start(EventCallback callback);

      /**
       * @brief Stops background monitoring.
       *
       * This method stops the background thread and releases all
       * associated resources. The listener can be restarted with Start().
       */
      void Stop();

    private:
      /**
       * @brief Main monitoring loop running in a background thread.
       *
       * This method continuously listens for udev events and dispatches
       * them to the user callback when video4linux devices are detected.
       */
      void MonitorLoop();

      EventCallback callback_;                   ///< User-provided callback for device events.
      std::thread monitor_thread_;               ///< Background thread for udev monitoring.
      std::atomic<bool> is_running_{false};      ///< Atomic flag indicating the monitoring state.
      int pipe_fds_[2]{-1, -1};                  ///< File descriptors for the event pipe (wake-up mechanism).
  };
} // namespace XCamera::Data::Drivers::Udev

#endif // XCAMERA_DATA_DRIVERS_UDEV_UDEV_LISTENER_H_
