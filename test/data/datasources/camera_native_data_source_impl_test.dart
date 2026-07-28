// test/data/datasources/camera_native_data_source_impl_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/data/datasources/camera_native_data_source_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('xcamera');
  final dataSource = CameraNativeDataSourceImpl(channel);

  group('CameraNativeDataSourceImpl', () {
    test('getAvailableCameras invokes availableCameras method', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'availableCameras');
        expect(methodCall.arguments, null);
        return [
          {'index': 0},
        ];
      });

      final result = await dataSource.getAvailableCameras();
      expect(result.first['index'], 0);
    });

    test('getSupportedFormats invokes getSupportedFormats method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'getSupportedFormats');
        expect(methodCall.arguments['node'], '/dev/video0');
        return [
          {'pixelFormat': 1},
        ];
      });

      final result = await dataSource.getSupportedFormats('/dev/video0');
      expect(result.first['pixelFormat'], 1);
    });

    test('enumerateFrameSizes invokes enumerateFrameSizes method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'enumerateFrameSizes');
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['pixelFormat'], 123);
        return [
          {'type': 1},
        ];
      });

      final result = await dataSource.enumerateFrameSizes(deviceNode: '/dev/video0', pixelFormatBitmask: 123);
      expect(result.first['type'], 1);
    });

    test('enumerateFrameIntervals invokes enumerateFrameIntervals method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'enumerateFrameIntervals');
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['pixelFormat'], 123);
        expect(methodCall.arguments['width'], 640);
        expect(methodCall.arguments['height'], 480);
        return [
          {'fps': 30.0},
        ];
      });

      final result = await dataSource.enumerateFrameIntervals(
        deviceNode: '/dev/video0',
        pixelFormatBitmask: 123,
        width: 640,
        height: 480,
      );
      expect(result, isNotEmpty);
    });

    test('initialize invokes initializeCamera method and returns textureId', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'initializeCamera');
        expect(methodCall.arguments['node'], '/dev/video0');
        return 42;
      });

      final textureId = await dataSource.initialize('/dev/video0');
      expect(textureId, 42);
    });

    test('initialize throws PlatformException when channel returns null', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return null;
      });

      expect(
        () => dataSource.initialize('/dev/video0'),
        throwsA(isA<PlatformException>()),
      );
    });

    test('startStreaming invokes startStreaming method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'startStreaming');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['width'], 640);
        expect(methodCall.arguments['height'], 480);
        expect(methodCall.arguments['pixelFormat'], 1);
        invoked = true;
        return null;
      });

      await dataSource.startStreaming(textureId: 42, node: '/dev/video0', width: 640, height: 480, pixelFormat: 1);
      expect(invoked, true);
    });

    test('takePicture invokes takePicture method and returns file path', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'takePicture');
        expect(methodCall.arguments['textureId'], 42);
        return '/tmp/snap_123.png';
      });

      final result = await dataSource.takePicture(42);
      expect(result, '/tmp/snap_123.png');
    });

    test('takePicture throws PlatformException when channel returns null', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return null;
      });

      expect(
        () => dataSource.takePicture(42),
        throwsA(isA<PlatformException>()),
      );
    });

    test('startRecording invokes startRecording method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'startRecording');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['enableAudio'], true);
        expect(methodCall.arguments.containsKey('filePath'), false);
        invoked = true;
        return null;
      });

      await dataSource.startRecording(42, enableAudio: true);
      expect(invoked, true);
    });

    test('pauseRecording invokes pauseRecording method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'pauseRecording');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.pauseRecording(42);
      expect(invoked, true);
    });

    test('resumeRecording invokes resumeRecording method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'resumeRecording');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.resumeRecording(42);
      expect(invoked, true);
    });

    test('stopRecording invokes stopRecording method and returns file path', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'stopRecording');
        expect(methodCall.arguments['textureId'], 42);
        return '/tmp/recorded.mp4';
      });

      final result = await dataSource.stopRecording(42);
      expect(result, '/tmp/recorded.mp4');
    });

    test('stopStreaming invokes stopStreaming method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'stopStreaming');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.stopStreaming(42);
      expect(invoked, true);
    });

    test('dispose invokes disposeCamera method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'disposeCamera');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.dispose(42);
      expect(invoked, true);
    });

    test('pausePreview invokes pausePreview method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'pausePreview');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.pausePreview(42);
      expect(invoked, true);
    });

    test('resumePreview invokes resumePreview method', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'resumePreview');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.resumePreview(42);
      expect(invoked, true);
    });

    test('savePreRollVideo invokes savePreRollVideo method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'savePreRollVideo');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['outputPath'], '/tmp/video.mp4');
        expect(methodCall.arguments['durationSeconds'], 10);
        return '/tmp/video.mp4';
      });

      final result = await dataSource.savePreRollVideo(
        textureId: 42,
        outputPath: '/tmp/video.mp4',
        durationSeconds: 10,
      );
      expect(result, '/tmp/video.mp4');
    });

    test('setControl invokes setControl method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setControl');
        expect(methodCall.arguments['node'], '/dev/video0');
        expect(methodCall.arguments['id'], 123);
        expect(methodCall.arguments['value'], 456);
        return true;
      });

      final result = await dataSource.setControl(
        node: '/dev/video0',
        controlId: 123,
        value: 456,
      );
      expect(result, true);
    });

    test('setRotationAndMirror invokes setRotationAndMirror method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setRotationAndMirror');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['rotation'], 90);
        expect(methodCall.arguments['mirror'], true);
        invoked = true;
        return null;
      });

      await dataSource.setRotationAndMirror(
        textureId: 42,
        rotation: 90,
        mirror: true,
      );
      expect(invoked, true);
    });

    test('setDigitalZoom invokes setDigitalZoom method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setDigitalZoom');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['zoom'], 2.0);
        expect(methodCall.arguments['panX'], 0.5);
        expect(methodCall.arguments['panY'], -0.5);
        invoked = true;
        return null;
      });

      await dataSource.setDigitalZoom(
        textureId: 42,
        zoom: 2.0,
        panX: 0.5,
        panY: -0.5,
      );
      expect(invoked, true);
    });

    test('setWatermarkConfig invokes setWatermarkConfig method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setWatermarkConfig');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['text'], 'test');
        expect(methodCall.arguments['enableTimestamp'], true);
        invoked = true;
        return null;
      });

      await dataSource.setWatermarkConfig(
        textureId: 42,
        text: 'test',
        enableTimestamp: true,
      );
      expect(invoked, true);
    });

    test('setCameraAssistOverlays invokes setCameraAssistOverlays method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setCameraAssistOverlays');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['focusPeaking'], true);
        expect(methodCall.arguments['zebraStripes'], false);
        invoked = true;
        return null;
      });

      await dataSource.setCameraAssistOverlays(
        textureId: 42,
        focusPeaking: true,
        zebraStripes: false,
      );
      expect(invoked, true);
    });

    test('setNightVision invokes setNightVision method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setNightVision');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['enable'], true);
        invoked = true;
        return null;
      });

      await dataSource.setNightVision(textureId: 42, enable: true);
      expect(invoked, true);
    });

    test('setChromaKey invokes setChromaKey method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setChromaKey');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['enable'], true);
        invoked = true;
        return null;
      });

      await dataSource.setChromaKey(textureId: 42, enable: true);
      expect(invoked, true);
    });

    test('setFisheyeCorrection invokes setFisheyeCorrection method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'setFisheyeCorrection');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['enable'], true);
        invoked = true;
        return null;
      });

      await dataSource.setFisheyeCorrection(textureId: 42, enable: true);
      expect(invoked, true);
    });

    test('startMotionDetection invokes startMotionDetection method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'startMotionDetection');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['threshold'], 30);
        invoked = true;
        return null;
      });

      await dataSource.startMotionDetection(textureId: 42, threshold: 30);
      expect(invoked, true);
    });

    test('stopMotionDetection invokes stopMotionDetection method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'stopMotionDetection');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.stopMotionDetection(textureId: 42);
      expect(invoked, true);
    });

    test('startVirtualCamera invokes startVirtualCamera method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'startVirtualCamera');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['deviceNode'], '/dev/video10');
        return true;
      });

      final result = await dataSource.startVirtualCamera(textureId: 42, deviceNode: '/dev/video10');
      expect(result, true);
    });

    test('stopVirtualCamera invokes stopVirtualCamera method with correct args', () async {
      bool invoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'stopVirtualCamera');
        expect(methodCall.arguments['textureId'], 42);
        invoked = true;
        return null;
      });

      await dataSource.stopVirtualCamera(textureId: 42);
      expect(invoked, true);
    });

    test('getPerformanceMetrics invokes getPerformanceMetrics method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'getPerformanceMetrics');
        expect(methodCall.arguments['textureId'], 42);
        return {
          'textureId': 42,
          'fps': 30.0,
          'latencyMs': 5.0,
          'bitrateKbps': 2000,
          'droppedFrames': 0,
          'frameWidth': 1280,
          'frameHeight': 720,
        };
      });

      final result = await dataSource.getPerformanceMetrics(42);
      expect(result['textureId'], 42);
      expect(result['fps'], 30.0);
    });

    test('exportDmaBuf invokes exportDmaBuf method with correct args', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        expect(methodCall.method, 'exportDmaBuf');
        expect(methodCall.arguments['textureId'], 42);
        expect(methodCall.arguments['bufferIndex'], 1);
        return 5;
      });

      final result = await dataSource.exportDmaBuf(textureId: 42, bufferIndex: 1);
      expect(result, 5);
    });
  });
}
