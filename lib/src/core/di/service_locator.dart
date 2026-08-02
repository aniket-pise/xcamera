// lib/src/core/di/service_locator.dart

import 'package:get_it/get_it.dart';

import '../../application/use_cases/dispose_use_case.dart';
import '../../application/use_cases/enumerate_frame_intervals_use_case.dart';
import '../../application/use_cases/enumerate_frame_sizes_use_case.dart';
import '../../application/use_cases/get_available_cameras_use_case.dart';
import '../../application/use_cases/get_supported_formats_use_case.dart';
import '../../application/use_cases/initialize_use_case.dart';
import '../../application/use_cases/pause_recording_use_case.dart';
import '../../application/use_cases/resume_recording_use_case.dart';
import '../../application/use_cases/pause_preview_use_case.dart';
import '../../application/use_cases/resume_preview_use_case.dart';
import '../../application/use_cases/start_image_stream_use_case.dart';
import '../../application/use_cases/stop_image_stream_use_case.dart';
import '../../application/use_cases/get_image_stream_use_case.dart';
import '../../application/use_cases/start_recording_use_case.dart';
import '../../application/use_cases/start_streaming_use_case.dart';
import '../../application/use_cases/stop_recording_use_case.dart';
import '../../application/use_cases/stop_streaming_use_case.dart';
import '../../application/use_cases/take_picture_use_case.dart';
import '../../application/use_cases/get_supported_controls_use_case.dart';
import '../../application/use_cases/set_control_use_case.dart';
import '../../application/use_cases/set_rotation_and_mirror_use_case.dart';
import '../../application/use_cases/get_performance_metrics_use_case.dart';
import '../../application/use_cases/save_pre_roll_video_use_case.dart';
import '../../application/use_cases/start_motion_detection_use_case.dart';
import '../../application/use_cases/stop_motion_detection_use_case.dart';
import '../../application/use_cases/start_virtual_camera_use_case.dart';
import '../../application/use_cases/stop_virtual_camera_use_case.dart';
import '../../application/use_cases/set_watermark_config_use_case.dart';
import '../../application/use_cases/set_digital_zoom_use_case.dart';
import '../../application/use_cases/set_camera_assist_overlays_use_case.dart';
import '../../application/use_cases/set_night_vision_use_case.dart';
import '../../application/use_cases/set_chroma_key_use_case.dart';
import '../../application/use_cases/set_fisheye_correction_use_case.dart';
import '../../application/use_cases/export_dma_buf_use_case.dart';
import '../../application/use_cases/start_rtsp_server_use_case.dart';
import '../../application/use_cases/stop_rtsp_server_use_case.dart';
import '../../application/use_cases/start_http_mjpeg_server_use_case.dart';
import '../../application/use_cases/stop_http_mjpeg_server_use_case.dart';

import '../../data/datasources/camera_native_data_source_impl.dart';
import '../../data/datasources/camera_native_data_source.dart';
import '../../data/repositories/camera_repository_impl.dart';
import '../../domain/repositories/camera_repository.dart';

/// Service locator instance for the camera module.
///
/// This global instance of [GetIt] is used to manage dependency injection
/// across the camera module, providing access to repositories, data sources,
/// and use cases throughout the application.
final sl = GetIt.instance;

/// Initializes the dependency injection service locator if not already set up.
///
/// This function registers all dependencies required by the camera module,
/// including:
/// - Native data source for platform communication
/// - Repository implementation for camera operations
/// - All use cases for camera management and capture operations
///
/// The initialization is idempotent - it only registers dependencies once.
/// Subsequent calls will not re-register already registered types.
void initServiceLocator() {
  // Check if the repository has already been registered to avoid duplication.
  if (!sl.isRegistered<CameraRepository>()) {
    // Register the native data source as a singleton for platform communication.
    sl.registerLazySingleton<CameraNativeDataSource>(() => CameraNativeDataSourceImpl());

    // Register the repository implementation with its data source dependency.
    sl.registerLazySingleton<CameraRepository>(() => CameraRepositoryImpl(sl<CameraNativeDataSource>()));

    // Register all use cases as factories for fresh instances on each request.
    sl.registerFactory(() => GetAvailableCamerasUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => GetSupportedFormatsUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => EnumerateFrameSizesUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => EnumerateFrameIntervalsUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => GetSupportedControlsUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => InitializeUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => DisposeUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartStreamingUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopStreamingUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => PausePreviewUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => ResumePreviewUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartImageStreamUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopImageStreamUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => GetImageStreamUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => TakePictureUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartRecordingUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => PauseRecordingUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => ResumeRecordingUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopRecordingUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SavePreRollVideoUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetControlUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetRotationAndMirrorUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetDigitalZoomUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetWatermarkConfigUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetCameraAssistOverlaysUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetNightVisionUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetChromaKeyUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => SetFisheyeCorrectionUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartMotionDetectionUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopMotionDetectionUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartVirtualCameraUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopVirtualCameraUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => GetPerformanceMetricsUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => ExportDmaBufUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartRtspServerUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopRtspServerUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StartHttpMjpegServerUseCase(sl<CameraRepository>()));
    sl.registerFactory(() => StopHttpMjpegServerUseCase(sl<CameraRepository>()));
  }
}
