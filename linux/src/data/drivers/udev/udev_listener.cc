// linux/src/data/drivers/udev/udev_listener.cc

#include <cstring>
#include <libudev.h>
#include <sys/select.h>
#include <unistd.h>

#include "udev_listener.h"

namespace XCamera::Data::Drivers::Udev {
  /**
   * @brief Constructs a UdevListener instance.
   *
   * Initializes the pipe file descriptors to -1 (invalid state).
   */
  UdevListener::UdevListener() {
    pipe_fds_[0] = -1;
    pipe_fds_[1] = -1;
  }

  /**
   * @brief Destructor.
   *
   * Automatically stops the background monitoring thread and cleans up
   * all resources.
   */
  UdevListener::~UdevListener() {
    Stop();
  }

  /**
   * @brief Starts background netlink monitoring for video4linux devices.
   *
   * This method sets up the udev monitoring infrastructure, creates a pipe
   * for event notification, and launches the background monitoring thread.
   *
   * @param callback Function invoked when a device event occurs.
   * @return true if monitoring started successfully, false otherwise.
   */
  bool UdevListener::Start(EventCallback callback) {
    // Return early if already running.
    if (is_running_) {
      return true;
    }

    // Store the user callback.
    callback_ = callback;
    is_running_ = true;

    // Create a pipe for waking up the monitor thread.
    if (pipe(pipe_fds_) < 0) {
      is_running_ = false;
      return false;
    }

    // Launch the background monitoring thread.
    monitor_thread_ = std::thread(&UdevListener::MonitorLoop, this);
    return true;
  }

  /**
   * @brief Stops background monitoring.
   *
   * This method signals the monitoring thread to stop, waits for it to
   * join, and cleans up all file descriptors.
   */
  void UdevListener::Stop() {
    if (!is_running_) {
      return;
    }

    // Signal the monitor thread to stop.
    is_running_ = false;
    if (pipe_fds_[1] >= 0) {
      char dummy = 'q';
      write(pipe_fds_[1], &dummy, 1);
    }

    // Wait for the monitor thread to finish.
    if (monitor_thread_.joinable()) {
      monitor_thread_.join();
    }

    // Clean up pipe file descriptors.
    if (pipe_fds_[0] >= 0) {
      close(pipe_fds_[0]);
      pipe_fds_[0] = -1;
    }

    if (pipe_fds_[1] >= 0) {
      close(pipe_fds_[1]);
      pipe_fds_[1] = -1;
    }
  }

  /**
   * @brief Main monitoring loop running in a background thread.
   *
   * This method sets up the udev monitor, filters for video4linux devices,
   * and continuously listens for device events. When an event occurs,
   * it invokes the user callback with the action and device node.
   */
  void UdevListener::MonitorLoop() {
    // Create a new udev context.
    struct udev* udev = udev_new();
    if (!udev) {
      return;
    }

    // Create a udev monitor for netlink events.
    struct udev_monitor* mon = udev_monitor_new_from_netlink(udev, "udev");
    if (!mon) {
      udev_unref(udev);
      return;
    }

    // Filter events to only include video4linux devices.
    udev_monitor_filter_add_match_subsystem_devtype(mon, "video4linux", nullptr);
    udev_monitor_enable_receiving(mon);

    // Get the file descriptor for the monitor.
    int fd = udev_monitor_get_fd(mon);

    // Main event loop.
    while (is_running_) {
      // Set up the file descriptor set for select().
      fd_set fds;
      FD_ZERO(&fds);
      FD_SET(fd, &fds);
      if (pipe_fds_[0] >= 0) {
        FD_SET(pipe_fds_[0], &fds);
      }

      // Wait for events on the monitor or pipe.
      int max_fd = std::max(fd, pipe_fds_[0]);
      int ret = select(max_fd + 1, &fds, nullptr, nullptr, nullptr);

      if (ret < 0) {
        break;
      }

      // Check if we were signaled to stop.
      if (!is_running_) {
        break;
      }

      // Check if the pipe was written to (stop signal).
      if (pipe_fds_[0] >= 0 && FD_ISSET(pipe_fds_[0], &fds)) {
        break;
      }

      // Process udev event.
      if (FD_ISSET(fd, &fds)) {
        struct udev_device* dev = udev_monitor_receive_device(mon);
        if (dev) {
          const char* action = udev_device_get_action(dev);
          const char* devnode = udev_device_get_devnode(dev);

          // Invoke the callback if valid.
          if (action && devnode && callback_) {
            callback_(std::string(action), std::string(devnode));
          }

          udev_device_unref(dev);
        }
      }
    }

    // Clean up udev resources.
    udev_monitor_unref(mon);
    udev_unref(udev);
  }
} // namespace XCamera::Data::Drivers::Udev
