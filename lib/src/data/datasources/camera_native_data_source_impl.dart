// lib/src/data/datasources/camera_native_data_source_impl.dart

import 'package:flutter/services.dart';

import 'camera_native_data_source.dart';

/// Implementation of [CameraNativeDataSource] utilizing Flutter's [MethodChannel].
///
/// This class handles all platform communication for camera operations using
/// Flutter's method channel mechanism. It translates Dart method calls into
/// platform-specific invocations and converts raw platform responses into
/// Dart data structures.
///
/// The implementation uses a default method channel name of 'xcamera' but
/// allows custom channel instances for flexibility.
class CameraNativeDataSourceImpl implements CameraNativeDataSource {
  /// The method channel used for platform communication.
  final MethodChannel _methodChannel;

  /// Event channels for receiving data from the native platform.
  static const EventChannel _imageStreamChannel = EventChannel('plugins.flutter.dev/xcamera/image_stream');
  static const EventChannel _deviceEventsChannel = EventChannel('plugins.flutter.dev/xcamera/device_events');
  static const EventChannel _motionEventsChannel = EventChannel('plugins.flutter.dev/xcamera/motion_events');

  /// Creates a [CameraNativeDataSourceImpl] instance.
  ///
  /// Parameters:
  /// - [methodChannel]: Optional custom method channel instance. Defaults to
  ///   a [MethodChannel] with the name 'xcamera'.
  const CameraNativeDataSourceImpl([
    this._methodChannel = const MethodChannel('xcamera'),
  ]);

  @override
  Future<List<Map<String, dynamic>>> getAvailableCameras() async {
    final List<dynamic>? result = await _methodChannel.invokeMethod<List<dynamic>>(
      'availableCameras',
    );

    if (result == null) {
      return const [];
    } else {
      return result.map((dynamic item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getSupportedFormats(String node) async {
    final List<dynamic>? result = await _methodChannel.invokeMethod<List<dynamic>>('getSupportedFormats', {
      'node': node,
    });

    if (result == null) {
      return const [];
    } else {
      return result.map((dynamic item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    }
  }

  @override
  Future<List<Map<String, dynamic>>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
  }) async {
    final List<dynamic>? result = await _methodChannel.invokeMethod<List<dynamic>>('enumerateFrameSizes', {
      'node': deviceNode,
      'pixelFormat': pixelFormatBitmask,
    });

    if (result == null) {
      return const [];
    } else {
      return result.map((dynamic item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    }
  }

  @override
  Future<List<Map<String, dynamic>>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required int width,
    required int height,
  }) async {
    final List<dynamic>? result = await _methodChannel.invokeMethod<List<dynamic>>('enumerateFrameIntervals', {
      'node': deviceNode,
      'pixelFormat': pixelFormatBitmask,
      'width': width,
      'height': height,
    });

    if (result == null) {
      return const [];
    } else {
      return result.map((dynamic item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getSupportedControls(String node) async {
    final List<dynamic>? result = await _methodChannel.invokeListMethod<dynamic>('getSupportedControls', {
      'node': node,
    });

    if (result == null) {
      return [];
    } else {
      return result.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
  }

  @override
  Future<int> initialize(String node) async {
    final int? result = await _methodChannel.invokeMethod<int>('initializeCamera', {
      'node': node,
    });

    if (result == null) {
      throw PlatformException(
        code: 'REGISTRATION_ERROR',
        message: 'Failed to initialize camera texture',
      );
    } else {
      return result;
    }
  }

  @override
  Future<void> dispose(int textureId) async {
    return await _methodChannel.invokeMethod<void>('disposeCamera', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> startStreaming({
    required int textureId,
    required String node,
    required int width,
    required int height,
    required int pixelFormat,
  }) async {
    return await _methodChannel.invokeMethod<void>('startStreaming', {
      'textureId': textureId,
      'node': node,
      'width': width,
      'height': height,
      'pixelFormat': pixelFormat,
    });
  }

  @override
  Future<void> stopStreaming(int textureId) async {
    return await _methodChannel.invokeMethod<void>('stopStreaming', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> pausePreview(int textureId) async {
    return await _methodChannel.invokeMethod<void>('pausePreview', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> resumePreview(int textureId) async {
    return await _methodChannel.invokeMethod<void>('resumePreview', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> startImageStream(int textureId) async {
    return await _methodChannel.invokeMethod<void>('startImageStream', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> stopImageStream(int textureId) async {
    return await _methodChannel.invokeMethod<void>('stopImageStream', {
      'textureId': textureId,
    });
  }

  @override
  Stream<Map<dynamic, dynamic>> get imageStream {
    return _imageStreamChannel.receiveBroadcastStream().cast<Map<dynamic, dynamic>>();
  }

  @override
  Future<String> takePicture(int textureId) async {
    final String? result = await _methodChannel.invokeMethod<String>('takePicture', {
      'textureId': textureId,
    });

    if (result == null) {
      throw PlatformException(
        code: 'CAPTURE_ERROR',
        message: 'Failed to capture picture from native texture',
      );
    } else {
      return result;
    }
  }

  @override
  Future<void> startRecording(int textureId, {bool enableAudio = true}) async {
    return await _methodChannel.invokeMethod<void>('startRecording', {
      'textureId': textureId,
      'enableAudio': enableAudio,
    });
  }

  @override
  Future<void> pauseRecording(int textureId) async {
    return await _methodChannel.invokeMethod<void>('pauseRecording', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> resumeRecording(int textureId) async {
    return await _methodChannel.invokeMethod<void>('resumeRecording', {
      'textureId': textureId,
    });
  }

  @override
  Future<String> stopRecording(int textureId) async {
    final String? result = await _methodChannel.invokeMethod<String>('stopRecording', {
      'textureId': textureId,
    });

    if (result == null) {
      throw PlatformException(
        code: 'RECORD_ERROR',
        message: 'Failed to stop video recording from native texture',
      );
    } else {
      return result;
    }
  }

  @override
  Future<String> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required int durationSeconds,
  }) async {
    final String? result = await _methodChannel.invokeMethod<String>('savePreRollVideo', {
      'textureId': textureId,
      'outputPath': outputPath,
      'durationSeconds': durationSeconds,
    });
    return result ?? '';
  }

  @override
  Future<bool> setControl({
    required String node,
    required int controlId,
    required int value,
  }) async {
    final bool? result = await _methodChannel.invokeMethod<bool>('setControl', {
      'node': node,
      'id': controlId,
      'value': value,
    });
    return result ?? false;
  }

  @override
  Future<void> setRotationAndMirror({
    required int textureId,
    required int rotation,
    required bool mirror,
  }) async {
    return await _methodChannel.invokeMethod<void>('setRotationAndMirror', {
      'textureId': textureId,
      'rotation': rotation,
      'mirror': mirror,
    });
  }

  @override
  Future<void> setDigitalZoom({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  }) async {
    return await _methodChannel.invokeMethod<void>('setDigitalZoom', {
      'textureId': textureId,
      'zoom': zoom,
      'panX': panX,
      'panY': panY,
    });
  }

  @override
  Future<void> setWatermarkConfig({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  }) async {
    return await _methodChannel.invokeMethod<void>('setWatermarkConfig', {
      'textureId': textureId,
      'text': text,
      'enableTimestamp': enableTimestamp,
    });
  }

  @override
  Future<void> setCameraAssistOverlays({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  }) async {
    return await _methodChannel.invokeMethod<void>('setCameraAssistOverlays', {
      'textureId': textureId,
      'focusPeaking': focusPeaking,
      'zebraStripes': zebraStripes,
    });
  }

  @override
  Future<void> setNightVision({required int textureId, required bool enable}) async {
    return await _methodChannel.invokeMethod<void>('setNightVision', {
      'textureId': textureId,
      'enable': enable,
    });
  }

  @override
  Future<void> setChromaKey({required int textureId, required bool enable}) async {
    return await _methodChannel.invokeMethod<void>('setChromaKey', {
      'textureId': textureId,
      'enable': enable,
    });
  }

  @override
  Future<void> setFisheyeCorrection({required int textureId, required bool enable}) async {
    return await _methodChannel.invokeMethod<void>('setFisheyeCorrection', {
      'textureId': textureId,
      'enable': enable,
    });
  }

  @override
  Future<void> startMotionDetection({required int textureId, required int threshold}) async {
    return await _methodChannel.invokeMethod<void>('startMotionDetection', {
      'textureId': textureId,
      'threshold': threshold,
    });
  }

  @override
  Future<void> stopMotionDetection({required int textureId}) async {
    return await _methodChannel.invokeMethod<void>('stopMotionDetection', {
      'textureId': textureId,
    });
  }

  @override
  Stream<Map<String, dynamic>> get motionEventsStream {
    return _motionEventsChannel.receiveBroadcastStream().map((dynamic event) {
      if (event is Map) {
        return Map<String, dynamic>.from(event);
      } else {
        return <String, dynamic>{};
      }
    });
  }

  @override
  Future<bool> startVirtualCamera({required int textureId, required String deviceNode}) async {
    final bool? result = await _methodChannel.invokeMethod<bool>('startVirtualCamera', {
      'textureId': textureId,
      'deviceNode': deviceNode,
    });
    return result ?? false;
  }

  @override
  Future<void> stopVirtualCamera({required int textureId}) async {
    return await _methodChannel.invokeMethod<void>('stopVirtualCamera', {
      'textureId': textureId,
    });
  }

  @override
  Future<Map<String, dynamic>> getPerformanceMetrics(int textureId) async {
    final Map<dynamic, dynamic>? result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>('getPerformanceMetrics', {
      'textureId': textureId,
    });
    return result != null ? Map<String, dynamic>.from(result) : <String, dynamic>{};
  }

  @override
  Stream<Map<String, dynamic>> get deviceEventsStream {
    return _deviceEventsChannel.receiveBroadcastStream().map((event) => Map<String, dynamic>.from(event as Map));
  }

  @override
  Future<int> exportDmaBuf({required int textureId, required int bufferIndex}) async {
    final int? fd = await _methodChannel.invokeMethod<int>('exportDmaBuf', {
      'textureId': textureId,
      'bufferIndex': bufferIndex,
    });
    return fd ?? -1;
  }

  @override
  Future<void> startRtspServer(int textureId, int port, String path) async {
    await _methodChannel.invokeMethod<void>('startRtspServer', {
      'textureId': textureId,
      'port': port,
      'path': path,
    });
  }

  @override
  Future<void> stopRtspServer(int textureId) async {
    await _methodChannel.invokeMethod<void>('stopRtspServer', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> startHttpMjpegServer(int textureId, int port, String path) async {
    await _methodChannel.invokeMethod<void>('startHttpMjpegServer', {
      'textureId': textureId,
      'port': port,
      'path': path,
    });
  }

  @override
  Future<void> stopHttpMjpegServer(int textureId) async {
    await _methodChannel.invokeMethod<void>('stopHttpMjpegServer', {
      'textureId': textureId,
    });
  }
}
