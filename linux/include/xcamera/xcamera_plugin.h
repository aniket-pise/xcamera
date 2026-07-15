// linux/include/xcamera/xcamera_plugin.h

#ifndef FLUTTER_PLUGIN_XCAMERA_PLUGIN_H_
#define FLUTTER_PLUGIN_XCAMERA_PLUGIN_H_

#include <flutter_linux/flutter_linux.h>

G_BEGIN_DECLS

#ifdef FLUTTER_PLUGIN_IMPL
#define FLUTTER_PLUGIN_EXPORT __attribute__((visibility("default")))
#else
#define FLUTTER_PLUGIN_EXPORT
#endif

/**
 * XcameraPlugin:
 *
 * Main plugin class for the XCamera Linux implementation.
 *
 * This class manages the plugin lifecycle and provides the interface
 * between the Flutter framework and the native camera functionality
 * on Linux systems using V4L2.
 */
typedef struct _XcameraPlugin XcameraPlugin;

/**
 * XcameraPluginClass:
 * @parent_class: The parent GObject class structure.
 *
 * Plugin class structure definition containing the parent class
 * for the XcameraPlugin.
 */
typedef struct {
	GObjectClass parent_class;
} XcameraPluginClass;

/**
 * xcamera_plugin_get_type:
 *
 * Gets the type identifier for the XcameraPlugin.
 *
 * This function returns the GType for the XcameraPlugin class, which
 * is used by the GObject type system for runtime type identification
 * and dynamic casting.
 *
 * Returns: A GType representing the XcameraPlugin type.
 */
FLUTTER_PLUGIN_EXPORT GType xcamera_plugin_get_type();

/**
 * xcamera_plugin_register_with_registrar:
 * @registrar: The Flutter plugin registrar providing the context
 *             for plugin registration.
 *
 * Registers the plugin with the Flutter plugin registrar.
 *
 * This function is called by the Flutter engine during plugin
 * registration. It sets up the method channel and initializes the
 * plugin for handling camera operations.
 */
FLUTTER_PLUGIN_EXPORT void xcamera_plugin_register_with_registrar(FlPluginRegistrar * registrar);

G_END_DECLS

#endif // FLUTTER_PLUGIN_XCAMERA_PLUGIN_H_
