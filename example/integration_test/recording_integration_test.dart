import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Camera recording integration test', (WidgetTester tester) async {
    debugPrint('Querying available cameras...');
    final List<CameraDescription> cameras = await availableCameras();
    expect(cameras, isNotEmpty, reason: 'No cameras found on host system.');

    final camera = cameras.first;
    debugPrint('Initializing camera: ${camera.name} (${camera.node})...');
    final controller = CameraController(camera, ResolutionPreset.medium);
    await controller.initialize();
    expect(controller.value.isInitialized, isTrue);

    debugPrint('Starting camera stream...');
    await controller.startStream();
    expect(controller.isStreaming, isTrue);

    debugPrint('Starting video recording...');
    await controller.startVideoRecording();
    expect(controller.value.isRecordingVideo, isTrue);

    debugPrint('Recording for 5 seconds...');
    await Future.delayed(const Duration(seconds: 5));

    debugPrint('Stopping video recording...');
    final file = await controller.stopVideoRecording();
    expect(file, isNotNull);

    debugPrint('Recorded video file path: ${file.path}');
    final ioFile = File(file.path);
    expect(await ioFile.exists(), isTrue);

    final length = await ioFile.length();
    debugPrint('Recorded video file size: $length bytes');
    expect(length, greaterThan(0));

    debugPrint('Disposing camera controller...');
    await controller.dispose();
    debugPrint('Recording test completed successfully!');
  });
}
