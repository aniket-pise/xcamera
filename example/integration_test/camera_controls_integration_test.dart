// example/integration_test/camera_controls_integration_test.dart

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Camera controls integration test', (WidgetTester tester) async {
    debugPrint('Querying available cameras on host system...');
    final List<CameraDescription> cameras = await availableCameras();
    
    if (cameras.isEmpty) {
      debugPrint('No cameras found on host system. Skipping integration test.');
      return;
    }

    final camera = cameras.first;
    debugPrint('Using camera: ${camera.name} (${camera.node})');
    
    final controller = CameraController(camera, ResolutionPreset.medium);
    await controller.initialize();
    expect(controller.value.isInitialized, isTrue);

    debugPrint('Starting camera preview stream...');
    await controller.startStream();
    expect(controller.isStreaming, isTrue);

    // Test 1: Digital Zoom & Pan Crop ROI
    debugPrint('Configuring digital zoom (2.0x, offset: 0.1, -0.1)...');
    await controller.setDigitalZoom(zoom: 2.0, panX: 0.1, panY: -0.1);

    // Test 2: OSD Watermark Text & Timestamp
    debugPrint('Configuring OSD Watermark (Text: "INTEGRATION TEST", enableTimestamp: true)...');
    await controller.setWatermarkConfig(text: 'INTEGRATION TEST', enableTimestamp: true);

    // Test 3: Camera Assist Overlays (Focus Peaking & Zebra Stripes)
    debugPrint('Enabling focus peaking and zebra stripes...');
    await controller.setCameraAssistOverlays(focusPeaking: true, zebraStripes: true);

    // Test 4: Night Vision
    debugPrint('Enabling low-light Night Vision mode...');
    await controller.setNightVision(true);

    // Test 5: Chroma Key
    debugPrint('Enabling Green Screen Chroma Key background removal...');
    await controller.setChromaKey(true);

    // Test 6: Fisheye Correction
    debugPrint('Enabling Lens Fisheye Barrel Distortion Correction...');
    await controller.setFisheyeCorrection(true);

    // Test 7: Image Streaming API
    debugPrint('Testing image stream API...');
    await controller.startImageStream((image) {
      debugPrint('Received frame in Dart: ${image.width}x${image.height}');
    });
    expect(controller.value.isImageStreaming, isTrue);
    await Future.delayed(const Duration(milliseconds: 500));
    await controller.stopImageStream();
    expect(controller.value.isImageStreaming, isFalse);

    // Test 8: Motion Detection API
    debugPrint('Testing motion detection API...');
    final subscription = CameraController.onMotionSnapshot.listen((snapshot) {
      debugPrint('Motion detected: ${snapshot.motionPercentage}%');
    });
    await controller.startMotionDetection(threshold: 20);
    await Future.delayed(const Duration(milliseconds: 500));
    await controller.stopMotionDetection();
    await subscription.cancel();

    // Test 9: Virtual Camera API (may fail if loopback device doesn't exist, so catch errors)
    debugPrint('Testing virtual camera API...');
    try {
      final success = await controller.startVirtualCamera(deviceNode: '/dev/video10');
      debugPrint('Start virtual camera success: $success');
      if (success) {
        await Future.delayed(const Duration(milliseconds: 500));
        await controller.stopVirtualCamera();
      }
    } catch (e) {
      debugPrint('Virtual camera not available/configured: $e');
    }

    // Test 10: Device Connections (Hotplug) API
    debugPrint('Testing device connections (hotplug) stream API...');
    final connSubscription = CameraController.deviceConnections.listen((event) {
      debugPrint('Device connection event: ${event.deviceNode} (${event.state})');
    });
    await Future.delayed(const Duration(milliseconds: 200));
    await connSubscription.cancel();

    // Test 11: Disable Night Vision, Chroma Key, Fisheye Correction, Overlays
    debugPrint('Disabling all applied camera filters and overlays...');
    await controller.setNightVision(false);
    await controller.setChromaKey(false);
    await controller.setFisheyeCorrection(false);
    await controller.setCameraAssistOverlays(focusPeaking: false, zebraStripes: false);

    debugPrint('Disposing camera controller...');
    await controller.dispose();
    debugPrint('Camera controls integration test completed successfully!');
  });
}
