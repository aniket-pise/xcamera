// linux/src/presentation/plugin/xcamera_plugin.cc

#include <atomic>
#include <cstring>
#include <ctime>
#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <linux/videodev2.h>
#include <memory>
#include <sys/utsname.h>
#include <unordered_map>

#include "../../../include/xcamera/xcamera_plugin.h"
#include "../../application/use_cases/enumerate_frame_intervals_use_case.h"
#include "../../application/use_cases/enumerate_frame_sizes_use_case.h"
#include "../../application/use_cases/get_available_cameras_use_case.h"
#include "../../application/use_cases/get_supported_formats_use_case.h"
#include "../../application/use_cases/pause_preview_use_case.h"
#include "../../application/use_cases/pause_recording_use_case.h"
#include "../../application/use_cases/resume_preview_use_case.h"
#include "../../application/use_cases/resume_recording_use_case.h"
#include "../../application/use_cases/start_image_stream_use_case.h"
#include "../../application/use_cases/start_recording_use_case.h"
#include "../../application/use_cases/start_streaming_use_case.h"
#include "../../application/use_cases/stop_image_stream_use_case.h"
#include "../../application/use_cases/stop_recording_use_case.h"
#include "../../application/use_cases/stop_streaming_use_case.h"
#include "../../application/use_cases/take_picture_use_case.h"
#include "../../data/repositories/camera_repository_impl.h"
#include "../../data/repositories/stream_repository_impl.h"
#include "../texture/camera_texture.h"

#include "xcamera_plugin_private.h"

#define XCAMERA_PLUGIN(obj)                                                    \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), xcamera_plugin_get_type(), XcameraPlugin))

struct PluginState {
  std::unordered_map<int64_t, XCameraTexture *> active_textures;

  std::shared_ptr<XCamera::Domain::Repositories::CameraRepository>
      camera_repository;
  std::shared_ptr<XCamera::Domain::Repositories::StreamRepository>
      stream_repository;

  std::unique_ptr<XCamera::Application::UseCases::GetAvailableCamerasUseCase>
      get_available_cameras_use_case;
  std::unique_ptr<XCamera::Application::UseCases::GetSupportedFormatsUseCase>
      get_supported_formats_use_case;
  std::unique_ptr<XCamera::Application::UseCases::EnumerateFrameSizesUseCase>
      enumerate_frame_sizes_use_case;
  std::unique_ptr<
      XCamera::Application::UseCases::EnumerateFrameIntervalsUseCase>
      enumerate_frame_intervals_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartStreamingUseCase>
      start_streaming_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopStreamingUseCase>
      stop_streaming_use_case;
  std::unique_ptr<XCamera::Application::UseCases::TakePictureUseCase>
      take_picture_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartRecordingUseCase>
      start_recording_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopRecordingUseCase>
      stop_recording_use_case;
  std::unique_ptr<XCamera::Application::UseCases::PauseRecordingUseCase>
      pause_recording_use_case;
  std::unique_ptr<XCamera::Application::UseCases::ResumeRecordingUseCase>
      resume_recording_use_case;
  std::unique_ptr<XCamera::Application::UseCases::PausePreviewUseCase>
      pause_preview_use_case;
  std::unique_ptr<XCamera::Application::UseCases::ResumePreviewUseCase>
      resume_preview_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartImageStreamUseCase>
      start_image_stream_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopImageStreamUseCase>
      stop_image_stream_use_case;

  PluginState() {
    camera_repository =
        std::make_shared<XCamera::Data::Repositories::CameraRepositoryImpl>();
    stream_repository =
        std::make_shared<XCamera::Data::Repositories::StreamRepositoryImpl>();

    get_available_cameras_use_case = std::make_unique<
        XCamera::Application::UseCases::GetAvailableCamerasUseCase>(
        camera_repository);
    get_supported_formats_use_case = std::make_unique<
        XCamera::Application::UseCases::GetSupportedFormatsUseCase>(
        camera_repository);
    enumerate_frame_sizes_use_case = std::make_unique<
        XCamera::Application::UseCases::EnumerateFrameSizesUseCase>(
        camera_repository);
    enumerate_frame_intervals_use_case = std::make_unique<
        XCamera::Application::UseCases::EnumerateFrameIntervalsUseCase>(
        camera_repository);
    start_streaming_use_case =
        std::make_unique<XCamera::Application::UseCases::StartStreamingUseCase>(
            stream_repository);
    stop_streaming_use_case =
        std::make_unique<XCamera::Application::UseCases::StopStreamingUseCase>(
            stream_repository);
    take_picture_use_case =
        std::make_unique<XCamera::Application::UseCases::TakePictureUseCase>(
            stream_repository);
    start_recording_use_case =
        std::make_unique<XCamera::Application::UseCases::StartRecordingUseCase>(
            stream_repository);
    stop_recording_use_case =
        std::make_unique<XCamera::Application::UseCases::StopRecordingUseCase>(
            stream_repository);
    pause_recording_use_case =
        std::make_unique<XCamera::Application::UseCases::PauseRecordingUseCase>(
            stream_repository);
    resume_recording_use_case = std::make_unique<
        XCamera::Application::UseCases::ResumeRecordingUseCase>(
        stream_repository);
    pause_preview_use_case =
        std::make_unique<XCamera::Application::UseCases::PausePreviewUseCase>(
            stream_repository);
    resume_preview_use_case =
        std::make_unique<XCamera::Application::UseCases::ResumePreviewUseCase>(
            stream_repository);
    start_image_stream_use_case = std::make_unique<
        XCamera::Application::UseCases::StartImageStreamUseCase>(
        stream_repository);
    stop_image_stream_use_case = std::make_unique<
        XCamera::Application::UseCases::StopImageStreamUseCase>(
        stream_repository);
  }
};

struct _XcameraPlugin {
  GObject parent_instance;
  FlPluginRegistrar *registrar;
  FlTextureRegistrar *texture_registrar;
  PluginState *state;
  FlEventChannel *image_stream_channel;
  bool is_image_streaming;
  std::atomic<bool> is_frame_pending;
};

G_DEFINE_TYPE(XcameraPlugin, xcamera_plugin, g_object_get_type())

static FlMethodResponse *available_cameras(XcameraPlugin *self) {
  std::vector<XCamera::Domain::Entities::CameraDescription> devices =
      self->state->get_available_cameras_use_case->Execute();

  g_autoptr(FlValue) result_list = fl_value_new_list();

  for (const auto &dev : devices) {
    g_autoptr(FlValue) camera_map = fl_value_new_map();
    fl_value_set_string_take(camera_map, "index", fl_value_new_int(dev.index));
    fl_value_set_string_take(camera_map, "node",
                             fl_value_new_string(dev.node.c_str()));
    fl_value_set_string_take(camera_map, "name",
                             fl_value_new_string(dev.name.c_str()));
    fl_value_set_string_take(camera_map, "driver",
                             fl_value_new_string(dev.driver.c_str()));
    fl_value_set_string_take(camera_map, "driverVersion",
                             fl_value_new_string(dev.driver_version.c_str()));
    fl_value_set_string_take(camera_map, "driverCapabilityBitmask",
                             fl_value_new_int(dev.driver_capabilities));
    fl_value_set_string_take(camera_map, "deviceCapabilityBitmask",
                             fl_value_new_int(dev.device_capabilities));
    fl_value_set_string_take(camera_map, "busInfo",
                             fl_value_new_string(dev.bus_info.c_str()));

    fl_value_append_take(result_list, g_steal_pointer(&camera_map));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(result_list));
}

static FlMethodResponse *get_supported_formats(XcameraPlugin *self,
                                               FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *node_val = fl_value_lookup_string(args, "node");
  if (!node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid 'node' parameter", nullptr));
  }
  const char *node = fl_value_get_string(node_val);

  std::vector<XCamera::Domain::Entities::VideoFormat> formats =
      self->state->get_supported_formats_use_case->Execute(node);

  g_autoptr(FlValue) result_list = fl_value_new_list();

  for (const auto &fmt : formats) {
    g_autoptr(FlValue) fmt_map = fl_value_new_map();
    fl_value_set_string_take(fmt_map, "pixelFormat",
                             fl_value_new_int(fmt.pixel_format));
    fl_value_set_string_take(
        fmt_map, "pixelFormatName",
        fl_value_new_string(fmt.pixel_format_name.c_str()));
    fl_value_set_string_take(fmt_map, "width", fl_value_new_int(fmt.width));
    fl_value_set_string_take(fmt_map, "height", fl_value_new_int(fmt.height));

    g_autoptr(FlValue) fps_list = fl_value_new_list();
    for (double fps : fmt.fps_list) {
      fl_value_append_take(fps_list, fl_value_new_float(fps));
    }
    fl_value_set_string_take(fmt_map, "fps", g_steal_pointer(&fps_list));

    fl_value_append_take(result_list, g_steal_pointer(&fmt_map));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(result_list));
}

static FlMethodResponse *enumerate_frame_sizes(XcameraPlugin *self,
                                               FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *node_val = fl_value_lookup_string(args, "node");
  FlValue *pf_val = fl_value_lookup_string(args, "pixelFormat");
  if (!node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING ||
      !pf_val || fl_value_get_type(pf_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid parameters", nullptr));
  }
  const char *node = fl_value_get_string(node_val);
  uint32_t pixel_format = fl_value_get_int(pf_val);

  std::vector<v4l2_frmsizeenum> sizes =
      self->state->enumerate_frame_sizes_use_case->Execute(node, pixel_format);

  g_autoptr(FlValue) result_list = fl_value_new_list();
  for (const auto &sz : sizes) {
    g_autoptr(FlValue) map = fl_value_new_map();
    fl_value_set_string_take(map, "index", fl_value_new_int(sz.index));
    fl_value_set_string_take(map, "pixelFormat",
                             fl_value_new_int(sz.pixel_format));
    fl_value_set_string_take(map, "type", fl_value_new_int(sz.type));

    g_autoptr(FlValue) value = fl_value_new_map();
    if (sz.type == V4L2_FRMSIZE_TYPE_DISCRETE) {
      g_autoptr(FlValue) discrete_map = fl_value_new_map();
      fl_value_set_string_take(discrete_map, "width",
                               fl_value_new_float(sz.discrete.width));
      fl_value_set_string_take(discrete_map, "height",
                               fl_value_new_float(sz.discrete.height));
      fl_value_set_string_take(value, "discrete",
                               g_steal_pointer(&discrete_map));
    } else if (sz.type == V4L2_FRMSIZE_TYPE_CONTINUOUS) {
      g_autoptr(FlValue) continuous_map = fl_value_new_map();

      g_autoptr(FlValue) min_map = fl_value_new_map();
      fl_value_set_string_take(min_map, "width",
                               fl_value_new_float(sz.stepwise.min_width));
      fl_value_set_string_take(min_map, "height",
                               fl_value_new_float(sz.stepwise.min_height));
      fl_value_set_string_take(continuous_map, "min",
                               g_steal_pointer(&min_map));

      g_autoptr(FlValue) max_map = fl_value_new_map();
      fl_value_set_string_take(max_map, "width",
                               fl_value_new_float(sz.stepwise.max_width));
      fl_value_set_string_take(max_map, "height",
                               fl_value_new_float(sz.stepwise.max_height));
      fl_value_set_string_take(continuous_map, "max",
                               g_steal_pointer(&max_map));

      fl_value_set_string_take(value, "continuous",
                               g_steal_pointer(&continuous_map));
    } else if (sz.type == V4L2_FRMSIZE_TYPE_STEPWISE) {
      g_autoptr(FlValue) stepwise_map = fl_value_new_map();

      g_autoptr(FlValue) min_map = fl_value_new_map();
      fl_value_set_string_take(min_map, "width",
                               fl_value_new_float(sz.stepwise.min_width));
      fl_value_set_string_take(min_map, "height",
                               fl_value_new_float(sz.stepwise.min_height));
      fl_value_set_string_take(stepwise_map, "min", g_steal_pointer(&min_map));

      g_autoptr(FlValue) max_map = fl_value_new_map();
      fl_value_set_string_take(max_map, "width",
                               fl_value_new_float(sz.stepwise.max_width));
      fl_value_set_string_take(max_map, "height",
                               fl_value_new_float(sz.stepwise.max_height));
      fl_value_set_string_take(stepwise_map, "max", g_steal_pointer(&max_map));

      g_autoptr(FlValue) step_map = fl_value_new_map();
      fl_value_set_string_take(step_map, "width",
                               fl_value_new_float(sz.stepwise.step_width));
      fl_value_set_string_take(step_map, "height",
                               fl_value_new_float(sz.stepwise.step_height));
      fl_value_set_string_take(stepwise_map, "step",
                               g_steal_pointer(&step_map));

      fl_value_set_string_take(value, "stepwise",
                               g_steal_pointer(&stepwise_map));
    }
    fl_value_set_string_take(map, "value", g_steal_pointer(&value));

    fl_value_append_take(result_list, g_steal_pointer(&map));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(result_list));
}

static FlMethodResponse *enumerate_frame_intervals(XcameraPlugin *self,
                                                   FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *node_val = fl_value_lookup_string(args, "node");
  FlValue *pf_val = fl_value_lookup_string(args, "pixelFormat");
  FlValue *w_val = fl_value_lookup_string(args, "width");
  FlValue *h_val = fl_value_lookup_string(args, "height");
  if (!node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING ||
      !pf_val || fl_value_get_type(pf_val) != FL_VALUE_TYPE_INT || !w_val ||
      fl_value_get_type(w_val) != FL_VALUE_TYPE_INT || !h_val ||
      fl_value_get_type(h_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid parameters", nullptr));
  }
  const char *node = fl_value_get_string(node_val);
  uint32_t pixel_format = fl_value_get_int(pf_val);
  uint32_t width = fl_value_get_int(w_val);
  uint32_t height = fl_value_get_int(h_val);

  std::vector<v4l2_frmivalenum> intervals =
      self->state->enumerate_frame_intervals_use_case->Execute(
          node, pixel_format, width, height);

  g_autoptr(FlValue) result_list = fl_value_new_list();
  for (const auto &ival : intervals) {
    g_autoptr(FlValue) map = fl_value_new_map();
    fl_value_set_string_take(map, "index", fl_value_new_int(ival.index));
    fl_value_set_string_take(map, "pixelFormat",
                             fl_value_new_int(ival.pixel_format));
    fl_value_set_string_take(map, "width", fl_value_new_int(ival.width));
    fl_value_set_string_take(map, "height", fl_value_new_int(ival.height));
    fl_value_set_string_take(map, "type", fl_value_new_int(ival.type));

    g_autoptr(FlValue) value = fl_value_new_map();
    if (ival.type == V4L2_FRMIVAL_TYPE_DISCRETE) {
      g_autoptr(FlValue) discrete_map = fl_value_new_map();
      fl_value_set_string_take(discrete_map, "numerator",
                               fl_value_new_int(ival.discrete.numerator));
      fl_value_set_string_take(discrete_map, "denominator",
                               fl_value_new_int(ival.discrete.denominator));
      fl_value_set_string_take(value, "discrete",
                               g_steal_pointer(&discrete_map));
    } else if (ival.type == V4L2_FRMIVAL_TYPE_CONTINUOUS) {
      g_autoptr(FlValue) continuous_map = fl_value_new_map();

      g_autoptr(FlValue) min_map = fl_value_new_map();
      fl_value_set_string_take(min_map, "numerator",
                               fl_value_new_int(ival.stepwise.min.numerator));
      fl_value_set_string_take(min_map, "denominator",
                               fl_value_new_int(ival.stepwise.min.denominator));
      fl_value_set_string_take(continuous_map, "min",
                               g_steal_pointer(&min_map));

      g_autoptr(FlValue) max_map = fl_value_new_map();
      fl_value_set_string_take(max_map, "numerator",
                               fl_value_new_int(ival.stepwise.max.numerator));
      fl_value_set_string_take(max_map, "denominator",
                               fl_value_new_int(ival.stepwise.max.denominator));
      fl_value_set_string_take(continuous_map, "max",
                               g_steal_pointer(&max_map));

      fl_value_set_string_take(value, "continuous",
                               g_steal_pointer(&continuous_map));
    } else if (ival.type == V4L2_FRMIVAL_TYPE_STEPWISE) {
      g_autoptr(FlValue) stepwise_map = fl_value_new_map();

      g_autoptr(FlValue) min_map = fl_value_new_map();
      fl_value_set_string_take(min_map, "numerator",
                               fl_value_new_int(ival.stepwise.min.numerator));
      fl_value_set_string_take(min_map, "denominator",
                               fl_value_new_int(ival.stepwise.min.denominator));
      fl_value_set_string_take(stepwise_map, "min", g_steal_pointer(&min_map));

      g_autoptr(FlValue) max_map = fl_value_new_map();
      fl_value_set_string_take(max_map, "numerator",
                               fl_value_new_int(ival.stepwise.max.numerator));
      fl_value_set_string_take(max_map, "denominator",
                               fl_value_new_int(ival.stepwise.max.denominator));
      fl_value_set_string_take(stepwise_map, "max", g_steal_pointer(&max_map));

      g_autoptr(FlValue) step_map = fl_value_new_map();
      fl_value_set_string_take(step_map, "numerator",
                               fl_value_new_int(ival.stepwise.step.numerator));
      fl_value_set_string_take(
          step_map, "denominator",
          fl_value_new_int(ival.stepwise.step.denominator));
      fl_value_set_string_take(stepwise_map, "step",
                               g_steal_pointer(&step_map));

      fl_value_set_string_take(value, "stepwise",
                               g_steal_pointer(&stepwise_map));
    }
    fl_value_set_string_take(map, "value", g_steal_pointer(&value));

    fl_value_append_take(result_list, g_steal_pointer(&map));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(result_list));
}

static FlMethodResponse *initialize_camera(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *node_val = fl_value_lookup_string(args, "node");
  if (!node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid camera node", nullptr));
  }

  XCameraTexture *texture = x_camera_texture_new();

  gboolean success = fl_texture_registrar_register_texture(
      self->texture_registrar, FL_TEXTURE(texture));
  if (!success) {
    g_object_unref(texture);
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "REGISTRATION_ERROR", "Failed to register texture with Flutter engine",
        nullptr));
  }

  int64_t texture_id = fl_texture_get_id(FL_TEXTURE(texture));
  self->state->active_textures[texture_id] = texture;

  g_autoptr(FlValue) result = fl_value_new_int(texture_id);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static FlMethodResponse *dispose_camera(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  // Stop active stream first via StopStreamingUseCase
  self->state->stop_streaming_use_case->Execute(texture_id);

  auto it = self->state->active_textures.find(texture_id);
  if (it == self->state->active_textures.end()) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "NOT_FOUND", "Texture ID not registered", nullptr));
  }

  XCameraTexture *texture = it->second;
  fl_texture_registrar_unregister_texture(self->texture_registrar,
                                          FL_TEXTURE(texture));
  g_object_unref(texture);
  self->state->active_textures.erase(it);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *start_streaming(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *node_val = fl_value_lookup_string(args, "node");
  FlValue *w_val = fl_value_lookup_string(args, "width");
  FlValue *h_val = fl_value_lookup_string(args, "height");
  FlValue *pf_val = fl_value_lookup_string(args, "pixelFormat");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT ||
      !node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING ||
      !w_val || fl_value_get_type(w_val) != FL_VALUE_TYPE_INT || !h_val ||
      fl_value_get_type(h_val) != FL_VALUE_TYPE_INT || !pf_val ||
      fl_value_get_type(pf_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid streaming parameters",
        nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  const char *node = fl_value_get_string(node_val);
  uint32_t width = fl_value_get_int(w_val);
  uint32_t height = fl_value_get_int(h_val);
  uint32_t pixel_format = fl_value_get_int(pf_val);

  // Look up texture
  auto tex_it = self->state->active_textures.find(texture_id);
  if (tex_it == self->state->active_textures.end()) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "NOT_FOUND", "Texture ID not registered", nullptr));
  }
  XCameraTexture *texture = tex_it->second;

  // Execute StartStreamingUseCase
  bool success = self->state->start_streaming_use_case->Execute(
      node, width, height, pixel_format, texture, self->texture_registrar);

  if (!success) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "STREAM_ERROR", "Failed to start streaming loop", nullptr));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *stop_streaming(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->state->stop_streaming_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *take_picture(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  uint8_t *rgba_buffer = nullptr;
  uint32_t width = 0;
  uint32_t height = 0;

  bool success = self->state->take_picture_use_case->Execute(
      texture_id, &rgba_buffer, &width, &height);

  if (!success || !rgba_buffer) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "CAPTURE_ERROR", "Failed to capture frame from texture buffer",
        nullptr));
  }

  GdkPixbuf *pixbuf =
      gdk_pixbuf_new_from_data(rgba_buffer, GDK_COLORSPACE_RGB, TRUE, 8, width,
                               height, width * 4, nullptr, nullptr);

  if (!pixbuf) {
    free(rgba_buffer);
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "COMPRESSION_ERROR", "Failed to construct GdkPixbuf", nullptr));
  }

  char filename[256];
  snprintf(filename, sizeof(filename), "/tmp/snap_%ld.png", time(nullptr));

  GError *error = nullptr;
  gboolean saved = gdk_pixbuf_save(pixbuf, filename, "png", &error, nullptr);
  g_object_unref(pixbuf);
  free(rgba_buffer);

  if (!saved) {
    g_autofree char *err_msg = g_strdup_printf(
        "Failed to save PNG: %s", error ? error->message : "unknown error");
    if (error)
      g_error_free(error);
    return FL_METHOD_RESPONSE(
        fl_method_error_response_new("WRITE_ERROR", err_msg, nullptr));
  }

  return FL_METHOD_RESPONSE(
      fl_method_success_response_new(fl_value_new_string(filename)));
}

static FlMethodResponse *start_recording(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  bool enable_audio = true;
  FlValue *enable_audio_val = fl_value_lookup_string(args, "enableAudio");
  if (enable_audio_val && fl_value_get_type(enable_audio_val) == FL_VALUE_TYPE_BOOL) {
    enable_audio = fl_value_get_bool(enable_audio_val);
  }

  bool success = self->state->start_recording_use_case->Execute(texture_id, enable_audio);
  if (!success) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "RECORD_ERROR", "Failed to start video recording session", nullptr));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *stop_recording(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  std::string file_path =
      self->state->stop_recording_use_case->Execute(texture_id);
  if (file_path.empty()) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "RECORD_ERROR", "Failed to stop recording or no active session",
        nullptr));
  }

  g_autoptr(FlValue) result_val = fl_value_new_string(file_path.c_str());
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result_val));
}

static FlMethodResponse *pause_recording(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->state->pause_recording_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *resume_recording(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->state->resume_recording_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *pause_preview(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->state->pause_preview_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *resume_preview(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->state->resume_preview_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodErrorResponse* image_stream_listen_cb(FlEventChannel* channel,
                                                     FlValue* args,
                                                     gpointer user_data) {
  return nullptr;
}

static FlMethodErrorResponse* image_stream_cancel_cb(FlEventChannel* channel,
                                                     FlValue* args,
                                                     gpointer user_data) {
  XcameraPlugin* self = XCAMERA_PLUGIN(user_data);
  self->is_image_streaming = false;
  return nullptr;
}

static FlMethodResponse *start_image_stream(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->is_image_streaming = true;
  self->is_frame_pending.store(false);

  self->state->start_image_stream_use_case->Execute(
      texture_id,
      [self, texture_id](const uint8_t *bytes, uint32_t width, uint32_t height) {
        // This callback is called from the background capture thread.
        // Skip frames if one is already pending on the UI thread to keep latency at zero.
        if (self->is_frame_pending.exchange(true)) {
          return;
        }

        // Copy the frame data and dispatch it to the main loop.
        struct FrameData {
          XcameraPlugin *plugin;
          int64_t texture_id;
          uint32_t width;
          uint32_t height;
          std::vector<uint8_t> data;
        };

        FrameData *fd = new FrameData{
            .plugin = self,
            .texture_id = texture_id,
            .width = width,
            .height = height,
            .data = std::vector<uint8_t>(bytes, bytes + width * height * 4)};

        g_idle_add(
            [](gpointer data) -> gboolean {
              FrameData *fd = static_cast<FrameData *>(data);
              XcameraPlugin *plugin = fd->plugin;

              // Clear the pending flag first to allow queuing the next frame
              plugin->is_frame_pending.store(false);

              // Check if plugin is active and is still streaming images
              if (plugin && plugin->is_image_streaming &&
                  plugin->image_stream_channel) {
                // Ensure the texture is still active
                auto it = plugin->state->active_textures.find(fd->texture_id);
                if (it != plugin->state->active_textures.end()) {
                  g_autoptr(FlValue) event = fl_value_new_map();
                  fl_value_set_string_take(
                      event, "textureId", fl_value_new_int(fd->texture_id));
                  fl_value_set_string_take(event, "width",
                                           fl_value_new_int(fd->width));
                  fl_value_set_string_take(event, "height",
                                           fl_value_new_int(fd->height));

                  g_autoptr(FlValue) planes = fl_value_new_list();
                  g_autoptr(FlValue) plane = fl_value_new_map();

                  g_autoptr(FlValue) bytes_val = fl_value_new_uint8_list(
                      fd->data.data(), fd->data.size());
                  fl_value_set_string_take(plane, "bytes",
                                           g_steal_pointer(&bytes_val));
                  fl_value_set_string_take(plane, "bytesPerRow",
                                           fl_value_new_int(fd->width * 4));
                  fl_value_set_string_take(plane, "bytesPerPixel",
                                           fl_value_new_int(4));
                  fl_value_append_take(planes, g_steal_pointer(&plane));

                  fl_value_set_string_take(event, "planes",
                                           g_steal_pointer(&planes));

                  fl_event_channel_send(plugin->image_stream_channel, event,
                                        nullptr, nullptr);
                }
              }

              delete fd;
              return G_SOURCE_REMOVE;
            },
            fd);
      });

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *stop_image_stream(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid texture ID", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);

  self->is_image_streaming = false;
  self->state->stop_image_stream_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static void xcamera_plugin_handle_method_call(XcameraPlugin *self,
                                              FlMethodCall *method_call) {
  g_autoptr(FlMethodResponse) response = nullptr;

  const gchar *method = fl_method_call_get_name(method_call);

  if (strcmp(method, "getPlatformVersion") == 0) {
    response = get_platform_version();
  } else if (strcmp(method, "availableCameras") == 0) {
    response = available_cameras(self);
  } else if (strcmp(method, "getSupportedFormats") == 0) {
    response =
        get_supported_formats(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "enumerateFrameSizes") == 0) {
    response =
        enumerate_frame_sizes(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "enumerateFrameIntervals") == 0) {
    response =
        enumerate_frame_intervals(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "initializeCamera") == 0) {
    response = initialize_camera(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "disposeCamera") == 0) {
    response = dispose_camera(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startStreaming") == 0) {
    response = start_streaming(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopStreaming") == 0) {
    response = stop_streaming(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "takePicture") == 0) {
    response = take_picture(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startRecording") == 0) {
    response = start_recording(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopRecording") == 0) {
    response = stop_recording(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "pauseRecording") == 0) {
    response = pause_recording(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "resumeRecording") == 0) {
    response = resume_recording(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "pausePreview") == 0) {
    response = pause_preview(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "resumePreview") == 0) {
    response = resume_preview(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startImageStream") == 0) {
    response = start_image_stream(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopImageStream") == 0) {
    response = stop_image_stream(self, fl_method_call_get_args(method_call));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

FlMethodResponse *get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  g_autofree gchar *version = g_strdup_printf("Linux %s", uname_data.version);
  g_autoptr(FlValue) result = fl_value_new_string(version);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static void xcamera_plugin_dispose(GObject *object) {
  XcameraPlugin *self = XCAMERA_PLUGIN(object);
  if (self->state) {
    for (auto const &[texture_id, texture] : self->state->active_textures) {
      fl_texture_registrar_unregister_texture(self->texture_registrar,
                                              FL_TEXTURE(texture));
      g_object_unref(texture);
    }
    self->state->active_textures.clear();

    delete self->state;
    self->state = nullptr;
  }
  if (self->image_stream_channel) {
    g_object_unref(self->image_stream_channel);
    self->image_stream_channel = nullptr;
  }
  G_OBJECT_CLASS(xcamera_plugin_parent_class)->dispose(object);
}

static void xcamera_plugin_class_init(XcameraPluginClass *klass) {
  G_OBJECT_CLASS(klass)->dispose = xcamera_plugin_dispose;
}

static void xcamera_plugin_init(XcameraPlugin *self) {
  self->registrar = nullptr;
  self->texture_registrar = nullptr;
  self->state = new PluginState();
  self->image_stream_channel = nullptr;
  self->is_image_streaming = false;
  self->is_frame_pending.store(false);
}

static void method_call_cb(FlMethodChannel *channel, FlMethodCall *method_call,
                           gpointer user_data) {
  XcameraPlugin *plugin = XCAMERA_PLUGIN(user_data);
  xcamera_plugin_handle_method_call(plugin, method_call);
}

void xcamera_plugin_register_with_registrar(FlPluginRegistrar *registrar) {
  XcameraPlugin *plugin =
      XCAMERA_PLUGIN(g_object_new(xcamera_plugin_get_type(), nullptr));
  plugin->registrar = registrar;
  plugin->texture_registrar =
      fl_plugin_registrar_get_texture_registrar(registrar);

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel =
      fl_method_channel_new(fl_plugin_registrar_get_messenger(registrar),
                            "xcamera", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      channel, method_call_cb, g_object_ref(plugin), g_object_unref);

  g_autoptr(FlStandardMethodCodec) event_codec = fl_standard_method_codec_new();
  plugin->image_stream_channel = fl_event_channel_new(
      fl_plugin_registrar_get_messenger(registrar),
      "xcamera/imageStream", FL_METHOD_CODEC(event_codec));
  fl_event_channel_set_stream_handlers(
      plugin->image_stream_channel,
      image_stream_listen_cb,
      image_stream_cancel_cb,
      g_object_ref(plugin),
      g_object_unref);

  g_object_unref(plugin);
}
