// linux/src/domain/entities/v4l2_control.h

#ifndef XCAMERA_DOMAIN_ENTITIES_V4L2_CONTROL_H_
#define XCAMERA_DOMAIN_ENTITIES_V4L2_CONTROL_H_

#include <cstdint>
#include <string>

namespace XCamera::Domain::Entities {
  /**
   * @brief Entity representing a V4L2 device hardware control parameter.
   *
   * This structure holds complete information about a single V4L2 control
   * available on a camera device. V4L2 controls are used to adjust various
   * hardware parameters of the camera sensor and image processing pipeline.
   *
   * Common V4L2 controls include:
   * - Image quality: brightness, contrast, saturation, hue
   * - Exposure: exposure time, gain, aperture
   * - Focus: focus position, auto-focus enable
   * - White balance: red/blue balance, auto-white balance enable
   * - Color effects: color effects, rotation, flip
   * - Other: zoom, pan, tilt, scene mode, power line frequency
   *
   * Each control has a defined value range, step size, and a default value.
   * Controls can be read-only (flags) or disabled depending on the device
   * state and capabilities.
   *
   * See also: V4L2 specification at https://www.kernel.org/doc/html/latest/userspace-api/media/v4l/
   */
  struct V4L2Control {
    /**
     * @brief V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
     *
     * This is the unique identifier for the control as defined in the
     * Linux V4L2 headers (linux/videodev2.h).
     */
    uint32_t id;

    /**
     * @brief Human-readable name of the control.
     *
     * This string provides a descriptive name for the control (e.g.,
     * "Brightness", "Contrast", "Exposure Time (Absolute)").
     */
    std::string name;

    /**
     * @brief Control type (V4L2_CTRL_TYPE_*).
     *
     * Specifies the data type of the control value:
     * - V4L2_CTRL_TYPE_INTEGER: Integer value
     * - V4L2_CTRL_TYPE_BOOLEAN: Boolean (0 or 1)
     * - V4L2_CTRL_TYPE_MENU: Menu selection
     * - V4L2_CTRL_TYPE_BUTTON: Button/action
     * - V4L2_CTRL_TYPE_INTEGER64: 64-bit integer
     * - V4L2_CTRL_TYPE_STRING: String value
     * - V4L2_CTRL_TYPE_BITMASK: Bitmask value
     * - V4L2_CTRL_TYPE_INTEGER_MENU: Integer menu selection
     */
    uint32_t type;

    /**
     * @brief Minimum valid value for the control.
     *
     * The lowest value that can be set for this control. For boolean
     * controls, this is typically 0.
     */
    int32_t minimum;

    /**
     * @brief Maximum valid value for the control.
     *
     * The highest value that can be set for this control. For boolean
     * controls, this is typically 1.
     */
    int32_t maximum;

    /**
     * @brief Step size between valid values.
     *
     * Valid values are: minimum + n * step, where n is a non-negative
     * integer such that the result does not exceed maximum.
     */
    int32_t step;

    /**
     * @brief Default value of the control.
     *
     * The factory default value for the control as defined by the
     * device driver.
     */
    int32_t default_value;

    /**
     * @brief Current value of the control.
     *
     * The current value read from the device. This may differ from
     * the default_value if the user has modified it.
     */
    int32_t current_value;

    /**
     * @brief Control flags (V4L2_CTRL_FLAG_*).
     *
     * Flags that provide additional information about the control:
     * - V4L2_CTRL_FLAG_DISABLED: Control is disabled/not available
     * - V4L2_CTRL_FLAG_GRABBED: Control is grabbed by another driver
     * - V4L2_CTRL_FLAG_READ_ONLY: Control is read-only
     * - V4L2_CTRL_FLAG_UPDATE: Control causes updates on change
     * - V4L2_CTRL_FLAG_INACTIVE: Control is inactive
     * - V4L2_CTRL_FLAG_SLIDER: Control is a slider
     * - V4L2_CTRL_FLAG_WRITE_ONLY: Control is write-only
     * - V4L2_CTRL_FLAG_VOLATILE: Control value can change spontaneously
     * - V4L2_CTRL_FLAG_HAS_PAYLOAD: Control has payload data
     * - V4L2_CTRL_FLAG_EXECUTE_ON_WRITE: Control executes on write
     * - V4L2_CTRL_FLAG_MODIFY_LAYOUT: Control modifies layout
     */
    uint32_t flags;
  };
} // namespace XCamera::Domain::Entities

#endif // XCAMERA_DOMAIN_ENTITIES_V4L2_CONTROL_H_
