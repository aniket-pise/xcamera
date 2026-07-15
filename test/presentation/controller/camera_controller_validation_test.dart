// test/presentation/controller/camera_controller_validation_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/presentation/controller/camera_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('xcamera');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'availableCameras') {
        return [
          {
            'index': 0,
            'node': '/dev/video0',
            'name': 'Test Camera',
            'driver': 'uvcvideo',
            'driverVersion': '1.0.0',
            'driverCapabilityBitmask': 1,
            'deviceCapabilityBitmask': 1,
            'busInfo': 'usb-1',
          },
        ];
      } else if (methodCall.method == 'getSupportedFormats') {
        return [
          {
            'pixelFormat': 1196444237,
            'pixelFormatName': 'MJPEG',
            'width': 640,
            'height': 480,
            'fps': [30.0],
          },
        ];
      } else if (methodCall.method == 'enumerateFrameSizes') {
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
        return 42;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  group('CameraController State Validation', () {
    const camera = CameraDescription(
      index: 0,
      node: '/dev/video0',
      name: 'Test Camera',
      driver: 'uvcvideo',
      driverVersion: '1.0.0',
      driverCapabilityBitmask: 1,
      driverCapabilities: {},
      deviceCapabilityBitmask: 1,
      deviceCapabilities: {},
      busInfo: 'usb-1',
    );

    test('initialize twice throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      await controller.initialize();
      expect(
        () => controller.initialize(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller is already initialized')),
      );
    });

    test('startStream before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.startStream(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized before streaming')),
      );
    });

    test('takePicture when not streaming throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      await controller.initialize();
      expect(
        () => controller.takePicture(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'You must start the camera stream before taking a picture')),
      );
    });

    test('takePicture before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.takePicture(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized before taking a picture')),
      );
    });

    test('startVideoRecording before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.startVideoRecording(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized before recording video')),
      );
    });

    test('startVideoRecording when not streaming throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      await controller.initialize();
      expect(
        () => controller.startVideoRecording(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera stream must be active to record video')),
      );
    });

    test('pauseVideoRecording before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.pauseVideoRecording(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized')),
      );
    });

    test('pauseVideoRecording when not recording throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      await controller.initialize();
      expect(
        () => controller.pauseVideoRecording(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Not recording video')),
      );
    });

    test('stopVideoRecording before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.stopVideoRecording(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized')),
      );
    });

    test('stopVideoRecording when not recording throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      await controller.initialize();
      expect(
        () => controller.stopVideoRecording(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Not recording video')),
      );
    });

    test('pausePreview before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.pausePreview(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized')),
      );
    });

    test('resumePreview before initialize throws exception', () async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      expect(
        () => controller.resumePreview(),
        throwsA(isA<CameraUnknownException>().having((e) => e.message, 'message', 'Camera controller must be initialized')),
      );
    });
  });
}
