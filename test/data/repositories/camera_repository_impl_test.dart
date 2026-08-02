// test/data/repositories/camera_repository_impl_test.dart

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/data/datasources/camera_native_data_source.dart';
import 'package:xcamera/src/data/repositories/camera_repository_impl.dart';

class FakeCameraNativeDataSource implements CameraNativeDataSource {
  final Object? Function(String method, Map<String, dynamic> args)? onCall;

  FakeCameraNativeDataSource({this.onCall});

  @override
  Future<List<Map<String, dynamic>>> getAvailableCameras() async {
    return (onCall?.call('getAvailableCameras', {}) as List?)?.cast<Map<String, dynamic>>() ?? [];
  }

  @override
  Future<List<Map<String, dynamic>>> getSupportedFormats(String node) async {
    return (onCall?.call('getSupportedFormats', {'node': node}) as List?)?.cast<Map<String, dynamic>>() ?? [];
  }

  @override
  Future<List<Map<String, dynamic>>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
  }) async {
    return (onCall?.call('enumerateFrameSizes', {
                  'deviceNode': deviceNode,
                  'pixelFormatBitmask': pixelFormatBitmask,
                })
                as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];
  }

  @override
  Future<List<Map<String, dynamic>>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required int width,
    required int height,
  }) async {
    return (onCall?.call('enumerateFrameIntervals', {
                  'deviceNode': deviceNode,
                  'pixelFormatBitmask': pixelFormatBitmask,
                  'width': width,
                  'height': height,
                })
                as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];
  }

  @override
  Future<int> initialize(String node) async {
    return onCall?.call('initialize', {'node': node}) as int? ?? 0;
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
  Future<String> takePicture(int textureId) async {
    return onCall?.call('takePicture', {'textureId': textureId}) as String? ?? '';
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
  Stream<Map<dynamic, dynamic>> get imageStream {
    final result = onCall?.call('imageStream', {});
    if (result is Stream<Map<dynamic, dynamic>>) {
      return result;
    }
    return const Stream<Map<dynamic, dynamic>>.empty();
  }

  @override
  Future<List<Map<String, dynamic>>> getSupportedControls(String node) async {
    return (onCall?.call('getSupportedControls', {'node': node}) as List?)?.cast<Map<String, dynamic>>() ?? [];
  }

  @override
  Future<bool> setControl({
    required String node,
    required int controlId,
    required int value,
  }) async {
    return onCall?.call('setControl', {'node': node, 'controlId': controlId, 'value': value}) as bool? ?? true;
  }

  @override
  Future<void> setRotationAndMirror({
    required int textureId,
    required int rotation,
    required bool mirror,
  }) async {
    onCall?.call('setRotationAndMirror', {
      'textureId': textureId,
      'rotation': rotation,
      'mirror': mirror,
    });
  }

  @override
  Stream<Map<String, dynamic>> get deviceEventsStream => const Stream<Map<String, dynamic>>.empty();

  @override
  Future<Map<String, dynamic>> getPerformanceMetrics(int textureId) async {
    return <String, dynamic>{
      'textureId': textureId,
      'fps': 30.0,
      'latencyMs': 5.0,
      'bitrateKbps': 2000,
      'droppedFrames': 0,
      'frameWidth': 1280,
      'frameHeight': 720,
    };
  }

  @override
  Future<String> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required int durationSeconds,
  }) async {
    return outputPath;
  }

  @override
  Stream<Map<String, dynamic>> get motionEventsStream => const Stream<Map<String, dynamic>>.empty();

  @override
  Future<void> startMotionDetection({required int textureId, required int threshold}) async {}

  @override
  Future<void> stopMotionDetection({required int textureId}) async {}

  @override
  Future<bool> startVirtualCamera({required int textureId, required String deviceNode}) async => true;

  @override
  Future<void> stopVirtualCamera({required int textureId}) async {}

  @override
  Future<void> setWatermarkConfig({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  }) async {}

  @override
  Future<void> setDigitalZoom({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  }) async {}

  @override
  Future<void> setCameraAssistOverlays({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  }) async {}

  @override
  Future<void> setNightVision({required int textureId, required bool enable}) async {}

  @override
  Future<void> setChromaKey({required int textureId, required bool enable}) async {}

  @override
  Future<void> setFisheyeCorrection({required int textureId, required bool enable}) async {}

  @override
  Future<int> exportDmaBuf({required int textureId, required int bufferIndex}) async => 42;

  @override
  Future<void> startRtspServer(int textureId, int port, String path) async {
    onCall?.call('startRtspServer', {
      'textureId': textureId,
      'port': port,
      'path': path,
    });
  }

  @override
  Future<void> stopRtspServer(int textureId) async {
    onCall?.call('stopRtspServer', {'textureId': textureId});
  }

  @override
  Future<void> startHttpMjpegServer(int textureId, int port, String path) async {
    onCall?.call('startHttpMjpegServer', {
      'textureId': textureId,
      'port': port,
      'path': path,
    });
  }

  @override
  Future<void> stopHttpMjpegServer(int textureId) async {
    onCall?.call('stopHttpMjpegServer', {'textureId': textureId});
  }
}

void main() {
  group('CameraRepositoryImpl Exception Mapping', () {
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

    test('getAvailableCameras throws CameraEnumerationException on ENUMERATION_ERROR', () async {
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          throw PlatformException(code: 'ENUMERATION_ERROR', message: 'V4L2 failed');
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      expect(
        () => repository.getAvailableCameras(),
        throwsA(isA<CameraEnumerationException>()),
      );
    });

    test('getAvailableCameras throws CameraUnknownException on other errors', () async {
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          throw PlatformException(code: 'UNKNOWN_CODE', message: 'Unexpected');
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      expect(
        () => repository.getAvailableCameras(),
        throwsA(isA<CameraUnknownException>()),
      );
    });

    test('getSupportedFormats throws CameraEnumerationException on ENUMERATION_ERROR', () async {
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          throw PlatformException(code: 'ENUMERATION_ERROR', message: 'Formats query failed');
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      expect(
        () => repository.getSupportedFormats(camera),
        throwsA(isA<CameraEnumerationException>()),
      );
    });

    test('initialize throws CameraUnknownException on REGISTRATION_ERROR', () async {
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          throw PlatformException(code: 'REGISTRATION_ERROR', message: 'Texture registration failed');
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      expect(
        () => repository.initialize(camera),
        throwsA(isA<CameraUnknownException>()),
      );
    });

    test('stopRecording throws CameraUnknownException on RECORD_ERROR', () async {
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          throw PlatformException(code: 'RECORD_ERROR', message: 'Failed to write close');
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      expect(
        () => repository.stopRecording(42),
        throwsA(isA<CameraUnknownException>()),
      );
    });

    test('pausePreview delegates to data source', () async {
      bool invoked = false;
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          expect(method, 'pausePreview');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      await repository.pausePreview(42);
      expect(invoked, true);
    });

    test('resumePreview delegates to data source', () async {
      bool invoked = false;
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          expect(method, 'resumePreview');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      await repository.resumePreview(42);
      expect(invoked, true);
    });

    test('startImageStream delegates to data source', () async {
      bool invoked = false;
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          expect(method, 'startImageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      await repository.startImageStream(42);
      expect(invoked, true);
    });

    test('stopImageStream delegates to data source', () async {
      bool invoked = false;
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          expect(method, 'stopImageStream');
          expect(args['textureId'], 42);
          invoked = true;
          return null;
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      await repository.stopImageStream(42);
      expect(invoked, true);
    });

    test('imageStream delegates to data source, filters by textureId, and maps events', () async {
      final controller = StreamController<Map<dynamic, dynamic>>(sync: true);
      final dataSource = FakeCameraNativeDataSource(
        onCall: (method, args) {
          if (method == 'imageStream') {
            return controller.stream;
          }
          return null;
        },
      );
      final repository = CameraRepositoryImpl(dataSource);
      final stream = repository.imageStream(42);

      final List<CameraImage> events = [];
      final subscription = stream.listen(events.add);

      controller.add({
        'textureId': 42,
        'width': 640,
        'height': 480,
        'planes': <Map<dynamic, dynamic>>[
          {
            'bytes': Uint8List(0),
            'bytesPerRow': 640 * 4,
          },
        ],
      });
      controller.add({
        'textureId': 100, // Filtered out
        'width': 320,
        'height': 240,
        'planes': <Map<dynamic, dynamic>>[],
      });

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(events.length, 1);
      expect(events[0].width, 640);
      expect(events[0].height, 480);

      await subscription.cancel();
      await controller.close();
    });
  });
}
