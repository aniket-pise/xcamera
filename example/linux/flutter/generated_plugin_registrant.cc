//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <xcamera/xcamera_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) xcamera_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "XcameraPlugin");
  xcamera_plugin_register_with_registrar(xcamera_registrar);
}
