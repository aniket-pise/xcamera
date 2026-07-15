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
  });
}
