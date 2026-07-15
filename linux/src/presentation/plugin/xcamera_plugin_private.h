// linux/src/presentation/plugin/xcamera_plugin_private.h

#ifndef XCAMERA_PRESENTATION_PLUGIN_XCAMERA_PLUGIN_PRIVATE_H_
#define XCAMERA_PRESENTATION_PLUGIN_XCAMERA_PLUGIN_PRIVATE_H_

#include <flutter_linux/flutter_linux.h>

#include "../../../include/xcamera/xcamera_plugin.h"

/**
 * get_platform_version:
 *
 * Handles the getPlatformVersion method call from Flutter.
 *
 * This function processes the platform version request from the
 * Flutter side and returns a response containing the Linux
 * distribution and kernel version information.
 *
 * Returns: A FlMethodResponse containing the platform version string,
 *          or an error response if the version cannot be determined.
 */
FlMethodResponse* get_platform_version();

#endif // XCAMERA_PRESENTATION_PLUGIN_XCAMERA_PLUGIN_PRIVATE_H_