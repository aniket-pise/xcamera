// test/application/use_cases/use_cases_test.dart

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/application/use_cases/initialize_use_case.dart';
import 'package:xcamera/src/application/use_cases/dispose_use_case.dart';
import 'package:xcamera/src/application/use_cases/start_streaming_use_case.dart';
import 'package:xcamera/src/application/use_cases/stop_streaming_use_case.dart';
import 'package:xcamera/src/application/use_cases/enumerate_frame_sizes_use_case.dart';
import 'package:xcamera/src/application/use_cases/enumerate_frame_intervals_use_case.dart';
import 'package:xcamera/src/application/use_cases/get_supported_formats_use_case.dart';
import 'package:xcamera/src/application/use_cases/get_available_cameras_use_case.dart';
import 'package:xcamera/src/application/use_cases/take_picture_use_case.dart';
import 'package:xcamera/src/application/use_cases/start_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/stop_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/pause_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/resume_recording_use_case.dart';
import 'package:xcamera/src/application/use_cases/pause_preview_use_case.dart';
import 'package:xcamera/src/application/use_cases/resume_preview_use_case.dart';
import 'package:xcamera/src/application/use_cases/start_image_stream_use_case.dart';
import 'package:xcamera/src/application/use_cases/stop_image_stream_use_case.dart';
import 'package:xcamera/src/application/use_cases/get_image_stream_use_case.dart';

class FakeCameraRepository implements CameraRepository {
  final Object? Function(String method, Map<String, dynamic> args)? onCall;

  FakeCameraRepository({this.onCall});

  @override
  Future<List<CameraDescription>> getAvailableCameras() async {
    return (onCall?.call('getAvailableCameras', {}) as List?)?.cast<CameraDescription>() ?? [];
  }

  @override
  Future<List<VideoFormat>> getSupportedFormats(CameraDescription camera) async {
    return (onCall?.call('getSupportedFormats', {'camera': camera}) as List?)?.cast<VideoFormat>() ?? [];
  }

  @override
  Future<List<FrameSize>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
    bool deepScan = false,
  }) async {
    return (onCall?.call('enumerateFrameSizes', {
                  'deviceNode': deviceNode,
                  'pixelFormatBitmask': pixelFormatBitmask,
                  'deepScan': deepScan,
                })
                as List?)
            ?.cast<FrameSize>() ??
        [];
  }

  @override
  Future<List<FrameInterval>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required Size frameSize,
  }) async {
    return (onCall?.call('enumerateFrameIntervals', {
                  'deviceNode': deviceNode,
                  'pixelFormatBitmask': pixelFormatBitmask,
                  'frameSize': frameSize,
                })
                as List?)
            ?.cast<FrameInterval>() ??
        [];
  }

  @override
  Future<int> initialize(CameraDescription camera) async {
    return onCall?.call('initialize', {'camera': camera}) as int? ?? 0;
  }

  @override
  Future<void> startStreaming({
    required int textureId,
    required String node,
    required int width,
    required int height,
    required int pixelFormat,
  }) async {
    onCall?.call('startStreaming', {
      'textureId': textureId,
      'node': node,
      'width': width,
      'height': height,
      'pixelFormat': pixelFormat,
    });
  }

  @override
  Future<void> stopStreaming(int textureId) async {
    onCall?.call('stopStreaming', {'textureId': textureId});
  }

  @override
  Future<XFile> takePicture(int textureId) async {
    return onCall?.call('takePicture', {'textureId': textureId}) as XFile? ?? XFile('');
  }

  @override
  Future<void> startRecording(int textureId, {bool enableAudio = true}) async {
    onCall?.call('startRecording', {'textureId': textureId, 'enableAudio': enableAudio});
  }

  @override
  Future<void> pauseRecording(int textureId) async {
    onCall?.call('pauseRecording', {'textureId': textureId});
  }

  @override
  Future<void> resumeRecording(int textureId) async {
    onCall?.call('resumeRecording', {'textureId': textureId});
  }

  @override
  Future<String> stopRecording(int textureId) async {
    return onCall?.call('stopRecording', {'textureId': textureId}) as String? ?? '';
  }

  @override
  Future<void> dispose(int textureId) async {
    onCall?.call('dispose', {'textureId': textureId});
  }

  @override
  Future<void> pausePreview(int textureId) async {
    onCall?.call('pausePreview', {'textureId': textureId});
  }

  @override
  Future<void> resumePreview(int textureId) async {
    onCall?.call('resumePreview', {'textureId': textureId});
  }

  @override
  Future<void> startImageStream(int textureId) async {
    onCall?.call('startImageStream', {'textureId': textureId});
  }

  @override
  Future<void> stopImageStream(int textureId) async {
    onCall?.call('stopImageStream', {'textureId': textureId});
  }

  @override
  Stream<CameraImage> imageStream(int textureId) {
    onCall?.call('imageStream', {'textureId': textureId});
    return const Stream<CameraImage>.empty();
  }
}

void main() {
  const camera = CameraDescription(
    index: 0,
    node: '/dev/video0',
    name: 'Integrated Camera',
    driver: 'uvcvideo',
    driverVersion: '5.15.0',
    driverCapabilityBitmask: 1,
    driverCapabilities: {},
    deviceCapabilityBitmask: 1,
    deviceCapabilities: {},
    busInfo: 'usb-1',
  );

  group('UseCases delegation to repository', () {
    test('GetAvailableCamerasUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'getAvailableCameras');
          invoked = true;
          return <CameraDescription>[];
        },
      );
      await GetAvailableCamerasUseCase(repository)();
      expect(invoked, true);
    });

    test('GetSupportedFormatsUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'getSupportedFormats');
          expect(args['camera'], camera);
          invoked = true;
          return <VideoFormat>[];
        },
      );
      await GetSupportedFormatsUseCase(repository)(camera);
      expect(invoked, true);
    });

    test('EnumerateFrameSizesUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'enumerateFrameSizes');
          expect(args['deviceNode'], '/dev/video0');
          expect(args['pixelFormatBitmask'], 1);
          expect(args['deepScan'], false);
          invoked = true;
          return <FrameSize>[];
        },
      );
      await EnumerateFrameSizesUseCase(repository)(deviceNode: '/dev/video0', pixelFormatBitmask: 1);
      expect(invoked, true);
    });

    test('EnumerateFrameIntervalsUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'enumerateFrameIntervals');
          expect(args['deviceNode'], '/dev/video0');
          expect(args['pixelFormatBitmask'], 1);
          expect(args['frameSize'], const Size(640, 480));
          invoked = true;
          return <FrameInterval>[];
        },
      );
      await EnumerateFrameIntervalsUseCase(repository)(deviceNode: '/dev/video0', pixelFormatBitmask: 1, frameSize: const Size(640, 480));
      expect(invoked, true);
    });

    test('InitializeUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'initialize');
          expect(args['camera'], camera);
          invoked = true;
          return 42;
        },
      );
      final textureId = await InitializeUseCase(repository)(camera);
      expect(textureId, 42);
      expect(invoked, true);
    });

    test('DisposeUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'dispose');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await DisposeUseCase(repository)(42);
      expect(invoked, true);
    });

    test('StartStreamingUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startStreaming');
          expect(args['textureId'], 42);
          expect(args['node'], '/dev/video0');
          expect(args['width'], 640);
          expect(args['height'], 480);
          expect(args['pixelFormat'], 1);
          invoked = true;
          return null;
        },
      );
      await StartStreamingUseCase(repository)(textureId: 42, node: '/dev/video0', width: 640, height: 480, pixelFormat: 1);
      expect(invoked, true);
    });

    test('StopStreamingUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'stopStreaming');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await StopStreamingUseCase(repository)(42);
      expect(invoked, true);
    });

    test('TakePictureUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'takePicture');
          expect(args['textureId'], 42);
          invoked = true;
          return XFile('photo.png');
        },
      );
      final photo = await TakePictureUseCase(repository)(42);
      expect(photo.path, 'photo.png');
      expect(invoked, true);
    });

    test('StartRecordingUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startRecording');
          expect(args['textureId'], 42);
          expect(args['enableAudio'], true);
          invoked = true;
          return null;
        },
      );
      await StartRecordingUseCase(repository)(42, enableAudio: true);
      expect(invoked, true);
    });

    test('PauseRecordingUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'pauseRecording');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await PauseRecordingUseCase(repository)(42);
      expect(invoked, true);
    });

    test('ResumeRecordingUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'resumeRecording');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await ResumeRecordingUseCase(repository)(42);
      expect(invoked, true);
    });

    test('StopRecordingUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'stopRecording');
          expect(args['textureId'], 42);
          invoked = true;
          return 'rec.mp4';
        },
      );
      final video = await StopRecordingUseCase(repository)(42);
      expect(video, 'rec.mp4');
      expect(invoked, true);
    });

    test('PausePreviewUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'pausePreview');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await PausePreviewUseCase(repository)(42);
      expect(invoked, true);
    });

    test('ResumePreviewUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'resumePreview');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await ResumePreviewUseCase(repository)(42);
      expect(invoked, true);
    });

    test('StartImageStreamUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'startImageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await StartImageStreamUseCase(repository)(42);
      expect(invoked, true);
    });

    test('StopImageStreamUseCase delegates correct method', () async {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'stopImageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      await StopImageStreamUseCase(repository)(42);
      expect(invoked, true);
    });

    test('GetImageStreamUseCase delegates correct method', () {
      bool invoked = false;
      final repository = FakeCameraRepository(
        onCall: (method, args) {
          expect(method, 'imageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return const Stream<CameraImage>.empty();
        },
      );
      final stream = GetImageStreamUseCase(repository)(42);
      expect(invoked, true);
      expect(stream, isA<Stream<CameraImage>>());
    });
  });
}
