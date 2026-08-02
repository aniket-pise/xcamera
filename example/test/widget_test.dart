// example/test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera_example/main.dart';

void main() {
  const MethodChannel channel = MethodChannel('xcamera');

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();

    // Set up mock method channel handler to return dummy cameras.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      switch (methodCall.method) {
        case 'availableCameras':
          return [
            {
              'index': 0,
              'node': '/dev/video0',
              'name': 'Test Front Camera',
              'driver': 'uvcvideo',
              'driverVersion': '1.0.0',
              'driverCapabilityBitmask': 0,
              'deviceCapabilityBitmask': 0,
              'busInfo': 'usb-1',
            },
            {
              'index': 1,
              'node': '/dev/video1',
              'name': 'Test Back Camera',
              'driver': 'uvcvideo',
              'driverVersion': '1.0.0',
              'driverCapabilityBitmask': 0,
              'deviceCapabilityBitmask': 0,
              'busInfo': 'usb-2',
            },
          ];
        case 'initializeCamera':
          return 42; // Returns fake textureId
        case 'getSupportedFormats':
          return [
            {
              'pixelFormat': 1196444237,
              'pixelFormatName': 'Motion-JPEG',
              'width': 640,
              'height': 480,
              'fps': [30.0, 15.0],
            },
          ];
        case 'startStreaming':
        case 'dispose':
        case 'stopStreaming':
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  testWidgets('BasicPreview renders camera list and initializes controller', (WidgetTester tester) async {
    // Pump the example application.
    await tester.pumpWidget(const MyApp());

    // Initially, it will trigger asynchronous camera discovery and controller initialization.
    // Let's settle the frame scheduler/event loop.
    await tester.pumpAndSettle();

    // Verify that the error screen or loading indicators are gone and the main layout is shown.
    final textWidgets = tester.widgetList<Text>(find.byType(Text));
    for (final text in textWidgets) {
      debugPrint('Text widget: "${text.data}"');
    }
    expect(find.byType(DropdownButton<CameraDescription>), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('Test Front Camera'), findsOneWidget);
  });
}
