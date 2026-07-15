// test/core/di/service_locator_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/core/di/service_locator.dart';
import 'package:xcamera/src/data/datasources/camera_native_data_source.dart';
import 'package:xcamera/src/domain/repositories/camera_repository.dart';
import 'package:xcamera/src/application/use_cases/dispose_use_case.dart';
import 'package:xcamera/src/application/use_cases/enumerate_frame_intervals_use_case.dart';
import 'package:xcamera/src/application/use_cases/enumerate_frame_sizes_use_case.dart';
import 'package:xcamera/src/application/use_cases/get_available_cameras_use_case.dart';
import 'package:xcamera/src/application/use_cases/get_supported_formats_use_case.dart';
import 'package:xcamera/src/application/use_cases/initialize_use_case.dart';
import 'package:xcamera/src/application/use_cases/pause_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/resume_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/start_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/start_streaming_use_case.dart';
import 'package:xcamera/src/application/use_cases/stop_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/stop_streaming_use_case.dart';
import 'package:xcamera/src/application/use_cases/take_picture_use_case.dart';

void main() {
  setUpAll(() {
    initServiceLocator();
  });

  group('ServiceLocator Registration', () {
    test('resolves core data sources and repositories', () {
      expect(sl.isRegistered<CameraNativeDataSource>(), isTrue);
      expect(sl<CameraNativeDataSource>(), isNotNull);

      expect(sl.isRegistered<CameraRepository>(), isTrue);
      expect(sl<CameraRepository>(), isNotNull);
    });

    test('resolves factories for all Use Cases', () {
      expect(sl.isRegistered<GetAvailableCamerasUseCase>(), isTrue);
      expect(sl.isRegistered<GetSupportedFormatsUseCase>(), isTrue);
      expect(sl.isRegistered<EnumerateFrameSizesUseCase>(), isTrue);
      expect(sl.isRegistered<EnumerateFrameIntervalsUseCase>(), isTrue);
      expect(sl.isRegistered<InitializeUseCase>(), isTrue);
      expect(sl.isRegistered<DisposeUseCase>(), isTrue);
      expect(sl.isRegistered<StartStreamingUseCase>(), isTrue);
      expect(sl.isRegistered<StopStreamingUseCase>(), isTrue);
      expect(sl.isRegistered<TakePictureUseCase>(), isTrue);
      expect(sl.isRegistered<StartRecordingUseCase>(), isTrue);
      expect(sl.isRegistered<StopRecordingUseCase>(), isTrue);
      expect(sl.isRegistered<PauseRecordingUseCase>(), isTrue);
      expect(sl.isRegistered<ResumeRecordingUseCase>(), isTrue);
    });
  });
}
