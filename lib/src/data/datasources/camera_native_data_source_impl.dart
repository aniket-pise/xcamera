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
  static const EventChannel _imageStreamChannel = EventChannel('xcamera/imageStream');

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
  Stream<Map<dynamic, dynamic>> get imageStream {
    return _imageStreamChannel.receiveBroadcastStream().cast<Map<dynamic, dynamic>>();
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
  Future<void> stopStreaming(int textureId) async {
    return await _methodChannel.invokeMethod<void>('stopStreaming', {
      'textureId': textureId,
    });
  }

  @override
  Future<void> dispose(int textureId) async {
    return await _methodChannel.invokeMethod<void>('disposeCamera', {
      'textureId': textureId,
    });
  }
}
