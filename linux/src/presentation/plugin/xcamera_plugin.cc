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
#include "../../application/use_cases/export_dma_buf_use_case.h"
#include "../../application/use_cases/get_available_cameras_use_case.h"
#include "../../application/use_cases/get_camera_controls_use_case.h"
#include "../../application/use_cases/get_performance_metrics_use_case.h"
#include "../../application/use_cases/get_supported_formats_use_case.h"
#include "../../application/use_cases/pause_preview_use_case.h"
#include "../../application/use_cases/pause_recording_use_case.h"
#include "../../application/use_cases/resume_preview_use_case.h"
#include "../../application/use_cases/resume_recording_use_case.h"
#include "../../application/use_cases/save_pre_roll_video_use_case.h"
#include "../../application/use_cases/set_camera_assist_overlays_use_case.h"
#include "../../application/use_cases/set_camera_control_use_case.h"
#include "../../application/use_cases/set_chroma_key_use_case.h"
#include "../../application/use_cases/set_digital_zoom_use_case.h"
#include "../../application/use_cases/set_fisheye_correction_use_case.h"
#include "../../application/use_cases/set_night_vision_use_case.h"
#include "../../application/use_cases/set_rotation_and_mirror_use_case.h"
#include "../../application/use_cases/set_watermark_config_use_case.h"
#include "../../application/use_cases/start_image_stream_use_case.h"
#include "../../application/use_cases/start_motion_detection_use_case.h"
#include "../../application/use_cases/start_recording_use_case.h"
#include "../../application/use_cases/start_streaming_use_case.h"
#include "../../application/use_cases/start_virtual_camera_use_case.h"
#include "../../application/use_cases/stop_image_stream_use_case.h"
#include "../../application/use_cases/stop_motion_detection_use_case.h"
#include "../../application/use_cases/stop_recording_use_case.h"
#include "../../application/use_cases/stop_streaming_use_case.h"
#include "../../application/use_cases/stop_virtual_camera_use_case.h"
#include "../../application/use_cases/take_picture_use_case.h"
#include "../../application/use_cases/start_rtsp_server_use_case.h"
#include "../../application/use_cases/stop_rtsp_server_use_case.h"
#include "../../application/use_cases/start_http_mjpeg_server_use_case.h"
#include "../../application/use_cases/stop_http_mjpeg_server_use_case.h"
#include "../../data/drivers/udev/udev_listener.h"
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
  std::unique_ptr<XCamera::Application::UseCases::GetCameraControlsUseCase>
      get_camera_controls_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetCameraControlUseCase>
      set_camera_control_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetRotationAndMirrorUseCase>
      set_rotation_and_mirror_use_case;
  std::unique_ptr<XCamera::Application::UseCases::GetPerformanceMetricsUseCase>
      get_performance_metrics_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SavePreRollVideoUseCase>
      save_pre_roll_video_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartMotionDetectionUseCase>
      start_motion_detection_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopMotionDetectionUseCase>
      stop_motion_detection_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartVirtualCameraUseCase>
      start_virtual_camera_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopVirtualCameraUseCase>
      stop_virtual_camera_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetWatermarkConfigUseCase>
      set_watermark_config_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetDigitalZoomUseCase>
      set_digital_zoom_use_case;
  std::unique_ptr<
      XCamera::Application::UseCases::SetCameraAssistOverlaysUseCase>
      set_camera_assist_overlays_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetNightVisionUseCase>
      set_night_vision_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetChromaKeyUseCase>
      set_chroma_key_use_case;
  std::unique_ptr<XCamera::Application::UseCases::SetFisheyeCorrectionUseCase>
      set_fisheye_correction_use_case;
  std::unique_ptr<XCamera::Application::UseCases::ExportDmaBufUseCase>
      export_dma_buf_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartRtspServerUseCase>
      start_rtsp_server_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopRtspServerUseCase>
      stop_rtsp_server_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StartHttpMjpegServerUseCase>
      start_http_mjpeg_server_use_case;
  std::unique_ptr<XCamera::Application::UseCases::StopHttpMjpegServerUseCase>
      stop_http_mjpeg_server_use_case;

  PluginState() {
    camera_repository =
        std::make_shared<XCamera::Data::Repositories::CameraRepositoryImpl>();
    stream_repository =
        std::make_shared<XCamera::Data::Repositories::StreamRepositoryImpl>();

    get_available_cameras_use_case = std::make_unique<
        XCamera::Application::UseCases::GetAvailableCamerasUseCase>(
        camera_repository);
    get_camera_controls_use_case = std::make_unique<
        XCamera::Application::UseCases::GetCameraControlsUseCase>(
        camera_repository);
    set_camera_control_use_case = std::make_unique<
        XCamera::Application::UseCases::SetCameraControlUseCase>(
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
    set_rotation_and_mirror_use_case = std::make_unique<
        XCamera::Application::UseCases::SetRotationAndMirrorUseCase>(
        stream_repository);
    get_performance_metrics_use_case = std::make_unique<
        XCamera::Application::UseCases::GetPerformanceMetricsUseCase>(
        stream_repository);
    save_pre_roll_video_use_case = std::make_unique<
        XCamera::Application::UseCases::SavePreRollVideoUseCase>(
        stream_repository);
    start_motion_detection_use_case = std::make_unique<
        XCamera::Application::UseCases::StartMotionDetectionUseCase>(
        stream_repository);
    stop_motion_detection_use_case = std::make_unique<
        XCamera::Application::UseCases::StopMotionDetectionUseCase>(
        stream_repository);
    start_virtual_camera_use_case = std::make_unique<
        XCamera::Application::UseCases::StartVirtualCameraUseCase>(
        stream_repository);
    stop_virtual_camera_use_case = std::make_unique<
        XCamera::Application::UseCases::StopVirtualCameraUseCase>(
        stream_repository);
    set_watermark_config_use_case = std::make_unique<
        XCamera::Application::UseCases::SetWatermarkConfigUseCase>(
        stream_repository);
    set_digital_zoom_use_case =
        std::make_unique<XCamera::Application::UseCases::SetDigitalZoomUseCase>(
            stream_repository);
    set_camera_assist_overlays_use_case = std::make_unique<
        XCamera::Application::UseCases::SetCameraAssistOverlaysUseCase>(
        stream_repository);
    set_night_vision_use_case =
        std::make_unique<XCamera::Application::UseCases::SetNightVisionUseCase>(
            stream_repository);
    set_chroma_key_use_case =
        std::make_unique<XCamera::Application::UseCases::SetChromaKeyUseCase>(
            stream_repository);
    set_fisheye_correction_use_case = std::make_unique<
        XCamera::Application::UseCases::SetFisheyeCorrectionUseCase>(
        stream_repository);
    export_dma_buf_use_case =
        std::make_unique<XCamera::Application::UseCases::ExportDmaBufUseCase>(
            stream_repository);
    start_rtsp_server_use_case =
        std::make_unique<XCamera::Application::UseCases::StartRtspServerUseCase>(
            stream_repository);
    stop_rtsp_server_use_case =
        std::make_unique<XCamera::Application::UseCases::StopRtspServerUseCase>(
            stream_repository);
    start_http_mjpeg_server_use_case =
        std::make_unique<XCamera::Application::UseCases::StartHttpMjpegServerUseCase>(
            stream_repository);
    stop_http_mjpeg_server_use_case =
        std::make_unique<XCamera::Application::UseCases::StopHttpMjpegServerUseCase>(
            stream_repository);
  }
};

struct _XcameraPlugin {
  GObject parent_instance;
  FlPluginRegistrar *registrar;
  FlTextureRegistrar *texture_registrar;
  PluginState *state;
  FlEventChannel *image_stream_channel;
  FlEventChannel *device_events_channel;
  FlEventChannel *motion_events_channel;
  std::unique_ptr<XCamera::Data::Drivers::Udev::UdevListener> udev_listener;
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
  if (enable_audio_val &&
      fl_value_get_type(enable_audio_val) == FL_VALUE_TYPE_BOOL) {
    enable_audio = fl_value_get_bool(enable_audio_val);
  }

  bool success =
      self->state->start_recording_use_case->Execute(texture_id, enable_audio);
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

static FlMethodErrorResponse *image_stream_listen_cb(FlEventChannel *channel,
                                                     FlValue *args,
                                                     gpointer user_data) {
  return nullptr;
}

static FlMethodErrorResponse *image_stream_cancel_cb(FlEventChannel *channel,
                                                     FlValue *args,
                                                     gpointer user_data) {
  XcameraPlugin *self = XCAMERA_PLUGIN(user_data);
  self->is_image_streaming = false;
  return nullptr;
}

static FlMethodErrorResponse *device_events_listen_cb(FlEventChannel *channel,
                                                      FlValue *args,
                                                      gpointer user_data) {
  XcameraPlugin *self = XCAMERA_PLUGIN(user_data);

  if (!self->udev_listener) {
    self->udev_listener =
        std::make_unique<XCamera::Data::Drivers::Udev::UdevListener>();
  }

  self->udev_listener->Start([self](const std::string &action,
                                    const std::string &deviceNode) {
    struct DeviceEventData {
      XcameraPlugin *plugin;
      std::string action;
      std::string device_node;
    };

    DeviceEventData *data = new DeviceEventData{
        .plugin = self,
        .action = action,
        .device_node = deviceNode,
    };

    g_idle_add(
        [](gpointer user_data) -> gboolean {
          DeviceEventData *ev = static_cast<DeviceEventData *>(user_data);
          XcameraPlugin *plugin = ev->plugin;

          if (plugin && plugin->device_events_channel) {
            g_autoptr(FlValue) map = fl_value_new_map();
            fl_value_set_string_take(
                map, "deviceNode",
                fl_value_new_string(ev->device_node.c_str()));
            fl_value_set_string_take(map, "action",
                                     fl_value_new_string(ev->action.c_str()));

            fl_event_channel_send(plugin->device_events_channel, map, nullptr,
                                  nullptr);
          }

          delete ev;
          return G_SOURCE_REMOVE;
        },
        data);
  });

  return nullptr;
}

static FlMethodErrorResponse *device_events_cancel_cb(FlEventChannel *channel,
                                                      FlValue *args,
                                                      gpointer user_data) {
  XcameraPlugin *self = XCAMERA_PLUGIN(user_data);
  if (self->udev_listener) {
    self->udev_listener->Stop();
  }
  return nullptr;
}

static FlMethodResponse *start_image_stream(XcameraPlugin *self,
                                            FlValue *args) {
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
      [self, texture_id](const uint8_t *bytes, uint32_t width, uint32_t height,
                         int64_t timestampUs, uintptr_t nativeBufferAddress) {
        // This callback is called from the background capture thread.
        // Skip frames if one is already pending on the UI thread to keep
        // latency at zero.
        if (self->is_frame_pending.exchange(true)) {
          return;
        }

        // Copy the frame data and dispatch it to the main loop.
        struct FrameData {
          XcameraPlugin *plugin;
          int64_t texture_id;
          uint32_t width;
          uint32_t height;
          int64_t timestamp_us;
          uintptr_t native_buffer_address;
          std::vector<uint8_t> data;
        };

        FrameData *fd = new FrameData{
            .plugin = self,
            .texture_id = texture_id,
            .width = width,
            .height = height,
            .timestamp_us = timestampUs,
            .native_buffer_address = nativeBufferAddress,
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
                  fl_value_set_string_take(event, "textureId",
                                           fl_value_new_int(fd->texture_id));
                  fl_value_set_string_take(event, "width",
                                           fl_value_new_int(fd->width));
                  fl_value_set_string_take(event, "height",
                                           fl_value_new_int(fd->height));
                  fl_value_set_string_take(event, "monotonicTimestampUs",
                                           fl_value_new_int(fd->timestamp_us));
                  fl_value_set_string_take(
                      event, "nativeBufferAddress",
                      fl_value_new_int(
                          static_cast<int64_t>(fd->native_buffer_address)));

                  g_autoptr(FlValue) planes = fl_value_new_list();
                  g_autoptr(FlValue) plane = fl_value_new_map();

                  g_autoptr(FlValue) bytes_val =
                      fl_value_new_uint8_list(fd->data.data(), fd->data.size());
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

static FlMethodResponse *get_supported_controls(XcameraPlugin *self,
                                                FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *node_val = fl_value_lookup_string(args, "node");
  if (!node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid camera node", nullptr));
  }
  const char *node = fl_value_get_string(node_val);

  std::vector<XCamera::Domain::Entities::V4L2Control> controls =
      self->state->get_camera_controls_use_case->Execute(node);

  g_autoptr(FlValue) result_list = fl_value_new_list();

  for (const auto &ctrl : controls) {
    g_autoptr(FlValue) map = fl_value_new_map();
    fl_value_set_string_take(map, "id", fl_value_new_int(ctrl.id));
    fl_value_set_string_take(map, "name",
                             fl_value_new_string(ctrl.name.c_str()));
    fl_value_set_string_take(map, "type", fl_value_new_int(ctrl.type));
    fl_value_set_string_take(map, "minimum", fl_value_new_int(ctrl.minimum));
    fl_value_set_string_take(map, "maximum", fl_value_new_int(ctrl.maximum));
    fl_value_set_string_take(map, "step", fl_value_new_int(ctrl.step));
    fl_value_set_string_take(map, "defaultValue",
                             fl_value_new_int(ctrl.default_value));
    fl_value_set_string_take(map, "currentValue",
                             fl_value_new_int(ctrl.current_value));
    fl_value_set_string_take(map, "flags", fl_value_new_int(ctrl.flags));

    fl_value_append_take(result_list, g_steal_pointer(&map));
  }

  return FL_METHOD_RESPONSE(fl_method_success_response_new(result_list));
}

static FlMethodResponse *set_control(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *node_val = fl_value_lookup_string(args, "node");
  FlValue *id_val = fl_value_lookup_string(args, "id");
  FlValue *val_val = fl_value_lookup_string(args, "value");

  if (!node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING ||
      !id_val || fl_value_get_type(id_val) != FL_VALUE_TYPE_INT || !val_val ||
      fl_value_get_type(val_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid setControl parameters",
        nullptr));
  }

  const char *node = fl_value_get_string(node_val);
  uint32_t control_id = fl_value_get_int(id_val);
  int32_t value = fl_value_get_int(val_val);

  bool success = self->state->set_camera_control_use_case->Execute(
      node, control_id, value);

  return FL_METHOD_RESPONSE(
      fl_method_success_response_new(fl_value_new_bool(success)));
}

static FlMethodResponse *set_rotation_and_mirror(XcameraPlugin *self,
                                                 FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *rot_val = fl_value_lookup_string(args, "rotation");
  FlValue *mir_val = fl_value_lookup_string(args, "mirror");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT || !rot_val ||
      fl_value_get_type(rot_val) != FL_VALUE_TYPE_INT || !mir_val ||
      fl_value_get_type(mir_val) != FL_VALUE_TYPE_BOOL) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS",
        "Missing or invalid setRotationAndMirror parameters", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  int rotation = fl_value_get_int(rot_val);
  bool mirror = fl_value_get_bool(mir_val);

  self->state->set_rotation_and_mirror_use_case->Execute(texture_id, rotation,
                                                         mirror);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *get_performance_metrics(XcameraPlugin *self,
                                                 FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  double fps = 0.0;
  double latency_ms = 0.0;
  uint32_t dropped = 0;

  bool success = self->state->get_performance_metrics_use_case->Execute(
      texture_id, &fps, &latency_ms, &dropped);

  g_autoptr(FlValue) map = fl_value_new_map();
  fl_value_set_string_take(map, "textureId", fl_value_new_int(texture_id));
  fl_value_set_string_take(map, "fps", fl_value_new_float(fps));
  fl_value_set_string_take(map, "latencyMs", fl_value_new_float(latency_ms));
  fl_value_set_string_take(map, "bitrateKbps", fl_value_new_int(0));
  fl_value_set_string_take(map, "droppedFrames", fl_value_new_int(dropped));

  return FL_METHOD_RESPONSE(fl_method_success_response_new(map));
}

static FlMethodResponse *save_pre_roll_video(XcameraPlugin *self,
                                             FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *path_val = fl_value_lookup_string(args, "outputPath");
  FlValue *dur_val = fl_value_lookup_string(args, "durationSeconds");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT ||
      !path_val || fl_value_get_type(path_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing parameters for savePreRollVideo",
        nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  const char *output_path = fl_value_get_string(path_val);
  uint32_t duration =
      (dur_val && fl_value_get_type(dur_val) == FL_VALUE_TYPE_INT)
          ? static_cast<uint32_t>(fl_value_get_int(dur_val))
          : 15;

  std::string saved_path = self->state->save_pre_roll_video_use_case->Execute(
      texture_id, output_path, duration);

  if (saved_path.empty()) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "SAVE_FAILED", "Failed to save pre-roll buffer to disk", nullptr));
  }

  g_autoptr(FlValue) result = fl_value_new_string(saved_path.c_str());
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static FlMethodErrorResponse *motion_events_listen_cb(FlEventChannel *channel,
                                                      FlValue *args,
                                                      gpointer user_data) {
  return nullptr;
}

static FlMethodErrorResponse *motion_events_cancel_cb(FlEventChannel *channel,
                                                      FlValue *args,
                                                      gpointer user_data) {
  return nullptr;
}

static FlMethodResponse *start_motion_detection(XcameraPlugin *self,
                                                FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *thresh_val = fl_value_lookup_string(args, "threshold");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  uint8_t threshold =
      (thresh_val && fl_value_get_type(thresh_val) == FL_VALUE_TYPE_INT)
          ? static_cast<uint8_t>(fl_value_get_int(thresh_val))
          : 25;

  self->state->start_motion_detection_use_case->Execute(
      texture_id, threshold, [self, texture_id](double motionScore) {
        struct MotionData {
          XcameraPlugin *plugin;
          int64_t texture_id;
          double score;
        };

        MotionData *md = new MotionData{
            .plugin = self,
            .texture_id = texture_id,
            .score = motionScore,
        };

        g_idle_add(
            [](gpointer data) -> gboolean {
              MotionData *m = static_cast<MotionData *>(data);
              XcameraPlugin *plugin = m->plugin;

              if (plugin && plugin->motion_events_channel) {
                struct timeval tv{};
                gettimeofday(&tv, nullptr);
                int64_t ts_us =
                    static_cast<int64_t>(tv.tv_sec) * 1000000 + tv.tv_usec;

                g_autoptr(FlValue) map = fl_value_new_map();
                fl_value_set_string_take(map, "textureId",
                                         fl_value_new_int(m->texture_id));
                fl_value_set_string_take(map, "motionPercentage",
                                         fl_value_new_float(m->score));
                fl_value_set_string_take(map, "isMotionDetected",
                                         fl_value_new_bool(m->score > 1.0));
                fl_value_set_string_take(map, "timestampUs",
                                         fl_value_new_int(ts_us));

                fl_event_channel_send(plugin->motion_events_channel, map,
                                      nullptr, nullptr);
              }

              delete m;
              return G_SOURCE_REMOVE;
            },
            md);
      });

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *stop_motion_detection(XcameraPlugin *self,
                                               FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  self->state->stop_motion_detection_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *start_virtual_camera(XcameraPlugin *self,
                                              FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *node_val = fl_value_lookup_string(args, "deviceNode");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT ||
      !node_val || fl_value_get_type(node_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing parameters for startVirtualCamera",
        nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  const char *device_node = fl_value_get_string(node_val);

  bool success = self->state->start_virtual_camera_use_case->Execute(
      texture_id, device_node);
  return FL_METHOD_RESPONSE(
      fl_method_success_response_new(fl_value_new_bool(success)));
}

static FlMethodResponse *stop_virtual_camera(XcameraPlugin *self,
                                             FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  self->state->stop_virtual_camera_use_case->Execute(texture_id);

  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *set_watermark_config(XcameraPlugin *self,
                                              FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *text_val = fl_value_lookup_string(args, "text");
  FlValue *ts_val = fl_value_lookup_string(args, "enableTimestamp");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  const char *text =
      (text_val && fl_value_get_type(text_val) == FL_VALUE_TYPE_STRING)
          ? fl_value_get_string(text_val)
          : "";
  bool enable_timestamp =
      (ts_val && fl_value_get_type(ts_val) == FL_VALUE_TYPE_BOOL)
          ? fl_value_get_bool(ts_val)
          : false;

  self->state->set_watermark_config_use_case->Execute(texture_id, text,
                                                      enable_timestamp);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *set_digital_zoom(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *zoom_val = fl_value_lookup_string(args, "zoom");
  FlValue *px_val = fl_value_lookup_string(args, "panX");
  FlValue *py_val = fl_value_lookup_string(args, "panY");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  double zoom = (zoom_val && fl_value_get_type(zoom_val) == FL_VALUE_TYPE_FLOAT)
                    ? fl_value_get_float(zoom_val)
                    : 1.0;
  double pan_x = (px_val && fl_value_get_type(px_val) == FL_VALUE_TYPE_FLOAT)
                     ? fl_value_get_float(px_val)
                     : 0.0;
  double pan_y = (py_val && fl_value_get_type(py_val) == FL_VALUE_TYPE_FLOAT)
                     ? fl_value_get_float(py_val)
                     : 0.0;

  self->state->set_digital_zoom_use_case->Execute(texture_id, zoom, pan_x,
                                                  pan_y);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *set_camera_assist_overlays(XcameraPlugin *self,
                                                    FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *fp_val = fl_value_lookup_string(args, "focusPeaking");
  FlValue *zs_val = fl_value_lookup_string(args, "zebraStripes");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  bool focus_peaking =
      (fp_val && fl_value_get_type(fp_val) == FL_VALUE_TYPE_BOOL)
          ? fl_value_get_bool(fp_val)
          : false;
  bool zebra_stripes =
      (zs_val && fl_value_get_type(zs_val) == FL_VALUE_TYPE_BOOL)
          ? fl_value_get_bool(zs_val)
          : false;

  self->state->set_camera_assist_overlays_use_case->Execute(
      texture_id, focus_peaking, zebra_stripes);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *set_night_vision(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *enable_val = fl_value_lookup_string(args, "enable");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  bool enable =
      (enable_val && fl_value_get_type(enable_val) == FL_VALUE_TYPE_BOOL)
          ? fl_value_get_bool(enable_val)
          : false;

  self->state->set_night_vision_use_case->Execute(texture_id, enable);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *set_chroma_key(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *enable_val = fl_value_lookup_string(args, "enable");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  bool enable =
      (enable_val && fl_value_get_type(enable_val) == FL_VALUE_TYPE_BOOL)
          ? fl_value_get_bool(enable_val)
          : false;

  self->state->set_chroma_key_use_case->Execute(texture_id, enable);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *set_fisheye_correction(XcameraPlugin *self,
                                                FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *enable_val = fl_value_lookup_string(args, "enable");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  bool enable =
      (enable_val && fl_value_get_type(enable_val) == FL_VALUE_TYPE_BOOL)
          ? fl_value_get_bool(enable_val)
          : false;

  self->state->set_fisheye_correction_use_case->Execute(texture_id, enable);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *export_dma_buf(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *idx_val = fl_value_lookup_string(args, "bufferIndex");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  uint32_t buffer_index =
      (idx_val && fl_value_get_type(idx_val) == FL_VALUE_TYPE_INT)
          ? fl_value_get_int(idx_val)
          : 0;

  int fd =
      self->state->export_dma_buf_use_case->Execute(texture_id, buffer_index);
  g_autoptr(FlValue) result = fl_value_new_int(fd);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static FlMethodResponse *start_rtsp_server(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *port_val = fl_value_lookup_string(args, "port");
  FlValue *path_val = fl_value_lookup_string(args, "path");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT ||
      !port_val || fl_value_get_type(port_val) != FL_VALUE_TYPE_INT ||
      !path_val || fl_value_get_type(path_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid server parameters", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  int port = fl_value_get_int(port_val);
  const char *path = fl_value_get_string(path_val);

  bool success = self->state->start_rtsp_server_use_case->Execute(texture_id, port, path);
  if (!success) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "SERVER_ERROR", "Failed to start RTSP server", nullptr));
  }
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *stop_rtsp_server(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);
  self->state->stop_rtsp_server_use_case->Execute(texture_id);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *start_http_mjpeg_server(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  FlValue *port_val = fl_value_lookup_string(args, "port");
  FlValue *path_val = fl_value_lookup_string(args, "path");

  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT ||
      !port_val || fl_value_get_type(port_val) != FL_VALUE_TYPE_INT ||
      !path_val || fl_value_get_type(path_val) != FL_VALUE_TYPE_STRING) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing or invalid server parameters", nullptr));
  }

  int64_t texture_id = fl_value_get_int(tid_val);
  int port = fl_value_get_int(port_val);
  const char *path = fl_value_get_string(path_val);

  bool success = self->state->start_http_mjpeg_server_use_case->Execute(texture_id, port, path);
  if (!success) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "SERVER_ERROR", "Failed to start HTTP MJPEG server", nullptr));
  }
  return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
}

static FlMethodResponse *stop_http_mjpeg_server(XcameraPlugin *self, FlValue *args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Arguments must be a Map", nullptr));
  }
  FlValue *tid_val = fl_value_lookup_string(args, "textureId");
  if (!tid_val || fl_value_get_type(tid_val) != FL_VALUE_TYPE_INT) {
    return FL_METHOD_RESPONSE(fl_method_error_response_new(
        "INVALID_ARGUMENTS", "Missing textureId parameter", nullptr));
  }
  int64_t texture_id = fl_value_get_int(tid_val);
  self->state->stop_http_mjpeg_server_use_case->Execute(texture_id);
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
  } else if (strcmp(method, "getSupportedControls") == 0) {
    response =
        get_supported_controls(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setControl") == 0) {
    response = set_control(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setRotationAndMirror") == 0) {
    response =
        set_rotation_and_mirror(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "getPerformanceMetrics") == 0) {
    response =
        get_performance_metrics(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "savePreRollVideo") == 0) {
    response = save_pre_roll_video(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startMotionDetection") == 0) {
    response =
        start_motion_detection(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopMotionDetection") == 0) {
    response =
        stop_motion_detection(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startVirtualCamera") == 0) {
    response = start_virtual_camera(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopVirtualCamera") == 0) {
    response = stop_virtual_camera(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setWatermarkConfig") == 0) {
    response = set_watermark_config(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setDigitalZoom") == 0) {
    response = set_digital_zoom(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setCameraAssistOverlays") == 0) {
    response =
        set_camera_assist_overlays(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setNightVision") == 0) {
    response = set_night_vision(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setChromaKey") == 0) {
    response = set_chroma_key(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "setFisheyeCorrection") == 0) {
    response =
        set_fisheye_correction(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "exportDmaBuf") == 0) {
    response = export_dma_buf(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startRtspServer") == 0) {
    response = start_rtsp_server(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopRtspServer") == 0) {
    response = stop_rtsp_server(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "startHttpMjpegServer") == 0) {
    response = start_http_mjpeg_server(self, fl_method_call_get_args(method_call));
  } else if (strcmp(method, "stopHttpMjpegServer") == 0) {
    response = stop_http_mjpeg_server(self, fl_method_call_get_args(method_call));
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
  if (self->device_events_channel) {
    g_object_unref(self->device_events_channel);
    self->device_events_channel = nullptr;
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
  self->device_events_channel = nullptr;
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
  plugin->image_stream_channel =
      fl_event_channel_new(fl_plugin_registrar_get_messenger(registrar),
                           "plugins.flutter.dev/xcamera/image_stream", FL_METHOD_CODEC(event_codec));
  fl_event_channel_set_stream_handlers(
      plugin->image_stream_channel, image_stream_listen_cb,
      image_stream_cancel_cb, g_object_ref(plugin), g_object_unref);

  g_autoptr(FlStandardMethodCodec) dev_event_codec =
      fl_standard_method_codec_new();
  plugin->device_events_channel =
      fl_event_channel_new(fl_plugin_registrar_get_messenger(registrar),
                           "plugins.flutter.dev/xcamera/device_events",
                           FL_METHOD_CODEC(dev_event_codec));
  fl_event_channel_set_stream_handlers(
      plugin->device_events_channel, device_events_listen_cb,
      device_events_cancel_cb, g_object_ref(plugin), g_object_unref);

  g_autoptr(FlStandardMethodCodec) motion_event_codec =
      fl_standard_method_codec_new();
  plugin->motion_events_channel =
      fl_event_channel_new(fl_plugin_registrar_get_messenger(registrar),
                           "plugins.flutter.dev/xcamera/motion_events",
                           FL_METHOD_CODEC(motion_event_codec));
  fl_event_channel_set_stream_handlers(
      plugin->motion_events_channel, motion_events_listen_cb,
      motion_events_cancel_cb, g_object_ref(plugin), g_object_unref);

  g_object_unref(plugin);
}
