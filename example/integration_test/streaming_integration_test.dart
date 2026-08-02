// example/integration_test/streaming_integration_test.dart

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Camera streaming and IP client loopback integration test', (WidgetTester tester) async {
    debugPrint('Querying available cameras on host system...');
    final List<CameraDescription> cameras = await availableCameras();
    
    if (cameras.isEmpty) {
      debugPrint('No cameras found on host system. Skipping streaming integration test.');
      return;
    }

    final camera = cameras.first;
    debugPrint('Using camera: ${camera.name} (${camera.node})');
    
    // Step 1: Initialize local camera controller.
    final localController = CameraController(camera, ResolutionPreset.medium);
    await localController.initialize();
    expect(localController.value.isInitialized, isTrue);

    // Start local camera stream so that frames are being captured and fed.
    debugPrint('Starting local camera preview stream...');
    await localController.startStream();
    expect(localController.isStreaming, isTrue);

    // Step 2: Start local RTSP stream server.
    const rtspPort = 8555; // Use 8555 to avoid port collision
    const rtspPath = '/live_test';
    debugPrint('Starting local RTSP stream server on port $rtspPort$rtspPath...');
    await localController.startRtspServer(port: rtspPort, path: rtspPath);

    // Step 3: Start local HTTP MJPEG stream server.
    const httpPort = 8085; // Use 8085 to avoid port collision
    const httpPath = '/stream_test';
    debugPrint('Starting local HTTP MJPEG stream server on port $httpPort$httpPath...');
    await localController.startHttpMjpegServer(port: httpPort, path: httpPath);

    // Give servers a brief moment to bind and initialize.
    await Future.delayed(const Duration(milliseconds: 500));

    // Step 4: Initialize IP camera controller connecting to the local RTSP server.
    final ipRtspUrl = 'rtsp://127.0.0.1:$rtspPort$rtspPath';
    debugPrint('Connecting IP Camera client to RTSP stream: $ipRtspUrl...');
    final ipController = CameraController.ipCamera(ipRtspUrl);
    
    await ipController.initialize();
    expect(ipController.value.isInitialized, isTrue);

    // Step 5: Start streaming from the RTSP client.
    debugPrint('Starting stream on RTSP client...');
    await ipController.startStream();
    expect(ipController.isStreaming, isTrue);

    // Stream for 2 seconds to verify loopback is stable.
    debugPrint('Streaming RTSP feed...');
    await Future.delayed(const Duration(seconds: 2));

    // Step 6: Clean up the IP Client connection.
    debugPrint('Stopping and disposing RTSP client...');
    await ipController.dispose();

    // Step 7: Stop the local streaming servers.
    debugPrint('Stopping local RTSP stream server...');
    await localController.stopRtspServer();

    debugPrint('Stopping local HTTP MJPEG stream server...');
    await localController.stopHttpMjpegServer();

    // Step 8: Clean up local camera controller.
    debugPrint('Disposing local camera controller...');
    await localController.dispose();
    
    debugPrint('Streaming integration test completed successfully!');
  });
}
