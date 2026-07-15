// test/xcamera_test.dart

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/presentation/controller/camera_controller.dart';
import 'package:xcamera/src/application/use_cases/initialize_use_case.dart';
import 'package:xcamera/src/application/use_cases/dispose_use_case.dart';
import 'package:xcamera/src/application/use_cases/start_streaming_use_case.dart';
import 'package:xcamera/src/application/use_cases/stop_streaming_use_case.dart';
import 'package:xcamera/src/data/repositories/camera_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('xcamera');

  const testCamera = CameraDescription(
    index: 0,
    node: '/dev/video0',
    name: 'Integrated Camera',
    driver: 'uvcvideo',
    driverVersion: '5.15.0',
    driverCapabilityBitmask: 0x84200001,
    driverCapabilities: {},
    deviceCapabilityBitmask: 0x04200001,
    deviceCapabilities: {},
    busInfo: 'usb-0000:00:14.0-1',
  );

  bool? lastEnableAudioReceived;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'availableCameras') {
        return [
          {
            'index': 0,
            'node': '/dev/video0',
            'name': 'Integrated Camera',
            'driver': 'uvcvideo',
            'driverVersion': '5.15.0',
            'driverCapabilityBitmask': 0x84200001,
            'deviceCapabilityBitmask': 0x04200001,
            'busInfo': 'usb-0000:00:14.0-1',
          },
        ];
      } else if (methodCall.method == 'getSupportedFormats') {
        expect(methodCall.arguments['node'], '/dev/video0');
        return [
          {
            'pixelFormat': 1196444237,
            'pixelFormatName': 'Motion-JPEG',
            'width': 640,
            'height': 480,
            'fps': [30.0, 15.0],
          },
        ];
      } else if (methodCall.method == 'enumerateFrameSizes') {
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['pixelFormat'], 1196444237);
        return [
          {
            'index': 0,
            'pixelFormat': 1196444237,
            'type': 1,
            'value': {
              'discrete': {'width': 640.0, 'height': 480.0},
            },
          },
        ];
      } else if (methodCall.method == 'enumerateFrameIntervals') {
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['pixelFormat'], 1196444237);
        expect(methodCall.arguments['width'], 640);
        expect(methodCall.arguments['height'], 480);
        return [
          {
            'index': 0,
            'pixelFormat': 1196444237,
            'width': 640,
            'height': 480,
            'type': 1,
            'value': {
              'discrete': {'numerator': 1, 'denominator': 30},
            },
          },
        ];
      } else if (methodCall.method == 'initializeCamera') {
        expect(methodCall.arguments['node'], '/dev/video0');
        return 42;
      } else if (methodCall.method == 'disposeCamera') {
        expect(methodCall.arguments['textureId'], 42);
        return null;
      } else if (methodCall.method == 'startStreaming') {
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['width'], 640);
        expect(methodCall.arguments['height'], 480);
        expect(methodCall.arguments['pixelFormat'], 1196444237);
        return null;
      } else if (methodCall.method == 'stopStreaming') {
        expect(methodCall.arguments['textureId'], 42);
        return null;
      } else if (methodCall.method == 'takePicture') {
        expect(methodCall.arguments['textureId'], 42);
        final File file = File('/tmp/snap_mock.png');
        await file.writeAsBytes(Uint8List.fromList([137, 80, 78, 71]));
        return '/tmp/snap_mock.png';
      } else if (methodCall.method == 'startRecording') {
        expect(methodCall.arguments['textureId'], 42);
        lastEnableAudioReceived = methodCall.arguments['enableAudio'];
        return null;
      } else if (methodCall.method == 'stopRecording') {
        expect(methodCall.arguments['textureId'], 42);
        return '/tmp/rec_mock.mp4';
      } else if (methodCall.method == 'pauseRecording') {
        expect(methodCall.arguments['textureId'], 42);
        return null;
      } else if (methodCall.method == 'pausePreview') {
        expect(methodCall.arguments['textureId'], 42);
        return null;
      } else if (methodCall.method == 'resumePreview') {
        expect(methodCall.arguments['textureId'], 42);
        return null;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('availableCameras returns correct description', () async {
    final cameras = await availableCameras();
    expect(cameras.length, 1);
    final camera = cameras.first;
    expect(camera.index, 0);
    expect(camera.node, '/dev/video0');
    expect(camera.name, 'Integrated Camera');
    expect(camera.driver, 'uvcvideo');
    expect(camera.driverVersion, '5.15.0');
    expect(camera.driverCapabilityBitmask, 0x84200001);
    expect(camera.deviceCapabilityBitmask, 0x04200001);
    expect(camera.busInfo, 'usb-0000:00:14.0-1');
    expect(
      camera.deviceCapabilities.contains(DeviceCapability.videoCapture),
      true,
    );
  });

  test('getSupportedFormats returns correct formats', () async {
    final formats = await CameraController.getSupportedFormats(testCamera);
    expect(formats.length, 1);
    final format = formats.first;
    expect(format.pixelFormat, 1196444237);
    expect(format.pixelFormatName, 'Motion-JPEG');
    expect(format.width, 640);
    expect(format.height, 480);
    expect(format.fps, [30.0, 15.0]);
  });

  test(
    'enumerateFrameSizes and enumerateFrameIntervals return correct values',
    () async {
      final sizes = await CameraController.enumerateFrameSizes(
        deviceNode: '/dev/video0',
        pixelFormatBitmask: 1196444237,
      );
      expect(sizes.length, 1);
      expect(sizes.first.type, FrameSizeType.discrete);
      expect(sizes.first.discrete, const Size(640, 480));

      final intervals = await CameraController.enumerateFrameIntervals(
        deviceNode: '/dev/video0',
        pixelFormatBitmask: 1196444237,
        frameSize: const Size(640, 480),
      );
      expect(intervals.length, 1);
      expect(intervals.first.type, FrameIntervalType.discrete);
      expect(intervals.first.fps, 30.0);
    },
  );

  test(
    'initializeCamera and disposeCamera initialize and dispose camera texture',
    () async {
      final repository = CameraRepositoryImpl();
      final textureId = await InitializeUseCase(repository)(testCamera);
      expect(textureId, 42);

      await DisposeUseCase(repository)(textureId);
    },
  );

  test(
    'startStreaming and stopStreaming start and stop camera stream',
    () async {
      final repository = CameraRepositoryImpl();
      await StartStreamingUseCase(repository)(
        textureId: 42,
        node: '/dev/video0',
        width: 640,
        height: 480,
        pixelFormat: 1196444237,
      );

      await StopStreamingUseCase(repository)(42);
    },
  );

  test(
    'CameraController manages the camera lifecycle and auto-detection',
    () async {
      final controller = CameraController(testCamera, ResolutionPreset.medium);
      expect(controller.isInitialized, false);
      expect(controller.isStreaming, false);

      await controller.initialize();
      expect(controller.isInitialized, true);
      expect(controller.pixelFormatBitmask, 1196444237);
      expect(controller.resolution, const Size(640, 480));
      expect(controller.frameInterval, 33333);
      expect(controller.textureId, 42);
      expect(controller.isStreaming, false);

      await controller.startStream();
      expect(controller.isStreaming, true);
      expect(controller.isStreamingPaused, false);

      await controller.stopStream();
      expect(controller.isStreaming, false);
      expect(controller.isStreamingPaused, true);

      await controller.dispose();
      expect(controller.isInitialized, false);
      expect(controller.textureId, null);
      expect(controller.isStreaming, false);
      expect(controller.isStreamingPaused, true);
    },
  );

  test('takePicture captures snapshot XFile', () async {
    final controller = CameraController(testCamera, ResolutionPreset.medium);
    await controller.initialize();
    await controller.startStream();

    final photo = await controller.takePicture();
    expect(photo, isA<XFile>());
    final bytes = await photo.readAsBytes();
    expect(bytes.sublist(0, 4), [137, 80, 78, 71]);

    await controller.dispose();
  });

  test('CameraController synchronous constructor and CameraValue properties', () async {
    final controller = CameraController(testCamera, ResolutionPreset.high);

    expect(controller.value.isInitialized, false);
    expect(controller.value.isRecordingVideo, false);
    expect(controller.value.isRecordingPaused, false);
    expect(controller.value.isStreamingImages, false);
    expect(controller.value.previewSize, null);
    expect(controller.value.aspectRatio, 1.0);

    await controller.initialize();

    expect(controller.value.isInitialized, true);
    expect(controller.value.previewSize, const Size(640, 480));
    expect(controller.value.aspectRatio, 640 / 480);
    expect(controller.value.isStreamingImages, false);

    await controller.startStream();
    expect(controller.value.isStreamingImages, true);

    await controller.stopStream();
    expect(controller.value.isStreamingImages, false);

    await controller.dispose();
  });

  test('CameraController video recording pause/resume lifecycle', () async {
    final controller = CameraController(testCamera, ResolutionPreset.medium);
    await controller.initialize();
    await controller.startStream();

    expect(controller.value.isRecordingVideo, false);

    await controller.startVideoRecording();
    expect(controller.value.isRecordingVideo, true);
    expect(controller.value.isRecordingPaused, false);

    await controller.pauseVideoRecording();
    expect(controller.value.isRecordingVideo, true);
    expect(controller.value.isRecordingPaused, true);

    await controller.resumeVideoRecording();
    expect(controller.value.isRecordingVideo, true);
    expect(controller.value.isRecordingPaused, false);

    final videoFile = await controller.stopVideoRecording();
    expect(videoFile, isA<XFile>());
    expect(videoFile.path, '/tmp/rec_mock.mp4');
    expect(controller.value.isRecordingVideo, false);
    expect(controller.value.isRecordingPaused, false);

    await controller.dispose();
  });

  test('CameraController startVideoRecording with enableAudio: false', () async {
    lastEnableAudioReceived = null;
    final controller = CameraController(testCamera, ResolutionPreset.medium);
    await controller.initialize();
    await controller.startStream();

    await controller.startVideoRecording(enableAudio: false);
    expect(lastEnableAudioReceived, false);

    await controller.dispose();
  });

  test('CameraController preview pause/resume lifecycle', () async {
    final controller = CameraController(testCamera, ResolutionPreset.medium);
    await controller.initialize();
    await controller.startStream();

    expect(controller.value.isPreviewPaused, false);
    expect(controller.isPreviewPaused, false);

    await controller.pausePreview();
    expect(controller.value.isPreviewPaused, true);
    expect(controller.isPreviewPaused, true);

    await controller.resumePreview();
    expect(controller.value.isPreviewPaused, false);
    expect(controller.isPreviewPaused, false);

    await controller.dispose();
  });
}
