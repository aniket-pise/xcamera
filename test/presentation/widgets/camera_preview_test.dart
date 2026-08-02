// test/presentation/widgets/camera_preview_test.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';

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
      } else if (methodCall.method == 'startStreaming') {
        return null;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  group('CameraPreview Widget Test', () {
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

    testWidgets('displays error UI if controller is not initialized', (WidgetTester tester) async {
      final controller = CameraController(camera, ResolutionPreset.medium);

      await tester.pumpWidget(MaterialApp(home: CameraPreview(controller)));
      await tester.pump();

      expect(find.text('Camera Error'), findsOneWidget);
      expect(
        find.textContaining('Camera controller must be initialized before rendering CameraPreview.'),
        findsOneWidget,
      );
    });

    testWidgets('renders Texture when controller is initialized', (WidgetTester tester) async {
      final controller = CameraController(camera, ResolutionPreset.medium);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CameraPreview(controller),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(Texture), findsOneWidget);
      final textureWidget = tester.widget<Texture>(find.byType(Texture));
      expect(textureWidget.textureId, 42);
    });
  });
}
