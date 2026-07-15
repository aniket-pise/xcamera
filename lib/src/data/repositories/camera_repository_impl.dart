// lib/src/data/repositories/camera_repository_impl.dart

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:cross_file/cross_file.dart';

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/camera_description.dart';
import '../../domain/entities/camera_image.dart';
import '../../domain/repositories/camera_repository.dart';
import '../../domain/value_objects/frame_size.dart';
import '../../domain/value_objects/frame_interval.dart';
import '../../domain/value_objects/video_format.dart';
import '../datasources/camera_native_data_source.dart';
import '../datasources/camera_native_data_source_impl.dart';
import '../models/camera_description_model.dart';
import '../models/video_format_model.dart';
import '../models/frame_interval_model.dart';
import '../models/frame_size_model.dart';

/// Concrete implementation of [CameraRepository] in the Data Layer.
///
/// This repository implementation coordinates the mapping between domain
/// entities and the lower level platform channels parsed via
/// [CameraNativeDataSource]. It handles all data transformation,
/// error handling, and platform communication for camera operations.
///
/// The implementation translates raw platform data into domain entities
/// and converts platform exceptions into domain-specific [CameraException]
/// types.
class CameraRepositoryImpl implements CameraRepository {
  /// The native data source used for platform communication.
  final CameraNativeDataSource _nativeDataSource;

  /// Creates a [CameraRepositoryImpl] instance.
  ///
  /// Parameters:
  /// - [_nativeDataSource]: The native data source client. Defaults to
  ///   [CameraNativeDataSourceImpl] if not provided.
  const CameraRepositoryImpl([
    this._nativeDataSource = const CameraNativeDataSourceImpl(),
  ]);

  @override
  Future<List<CameraDescription>> getAvailableCameras() async {
    try {
      return await _nativeDataSource.getAvailableCameras().then((List<Map<String, dynamic>> response) {
        return response.map((Map<String, dynamic> cameraDescription) {
          return CameraDescriptionModel.fromJson(cameraDescription);
        }).toList();
      });
    } on PlatformException catch (e) {
      if (e.code == 'ENUMERATION_ERROR') {
        throw CameraEnumerationException(e.message ?? 'Unknown native enumeration error');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<List<VideoFormat>> getSupportedFormats(
    CameraDescription camera,
  ) async {
    try {
      return await _nativeDataSource.getSupportedFormats(camera.node).then((List<Map<String, dynamic>> rawFormats) {
        return rawFormats.map((Map<String, dynamic> videoFormat) {
          return VideoFormatModel.fromJson(videoFormat);
        }).toList();
      });
    } on PlatformException catch (e) {
      if (e.code == 'ENUMERATION_ERROR') {
        throw CameraEnumerationException(e.message ?? 'Failed to enumerate camera formats');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<List<FrameSize>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
    bool deepScan = false,
  }) async {
    try {
      final List<Map<String, dynamic>> rawSizes = await _nativeDataSource.enumerateFrameSizes(deviceNode: deviceNode, pixelFormatBitmask: pixelFormatBitmask);
      final List<FrameSizeModel> frameSizes = rawSizes.map((Map<String, dynamic> frameSize) {
        return FrameSizeModel.fromJson(frameSize);
      }).toList();

      if (deepScan) {
        final List<FrameSize> deepSizes = [];
        for (final FrameSizeModel size in frameSizes) {
          final Size? discreteSize = size.discrete;
          if (discreteSize != null) {
            try {
              final List<FrameInterval> intervals = await enumerateFrameIntervals(
                deviceNode: deviceNode,
                pixelFormatBitmask: pixelFormatBitmask,
                frameSize: discreteSize,
              );

              deepSizes.add(size.copyWith(intervals: intervals));
            } catch (e) {
              deepSizes.add(size);
            }
          } else {
            deepSizes.add(size);
          }
        }
        return deepSizes;
      } else {
        return frameSizes;
      }
    } on PlatformException catch (e) {
      if (e.code == 'ENUMERATION_ERROR') {
        throw CameraEnumerationException(e.message ?? 'Failed to enumerate frame sizes');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<List<FrameInterval>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required Size frameSize,
  }) async {
    try {
      final List<Map<String, dynamic>> rawIntervals = await _nativeDataSource.enumerateFrameIntervals(
        deviceNode: deviceNode,
        pixelFormatBitmask: pixelFormatBitmask,
        width: frameSize.width.toInt(),
        height: frameSize.height.toInt(),
      );

      return rawIntervals.map((Map<String, dynamic> frameInterval) {
        return FrameIntervalModel.fromJson(frameInterval);
      }).toList();
    } on PlatformException catch (e) {
      if (e.code == 'ENUMERATION_ERROR') {
        throw CameraEnumerationException(e.message ?? 'Failed to enumerate frame intervals');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<int> initialize(CameraDescription camera) async {
    try {
      return await _nativeDataSource.initialize(camera.node);
    } on PlatformException catch (e) {
      if (e.code == 'REGISTRATION_ERROR') {
        throw CameraUnknownException(e.message ?? 'Failed to register and initialize camera texture');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error during initialization: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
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
    try {
      return await _nativeDataSource.startStreaming(
        textureId: textureId,
        node: node,
        width: width,
        height: height,
        pixelFormat: pixelFormat,
      );
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during startStreaming: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> pausePreview(int textureId) async {
    try {
      return await _nativeDataSource.pausePreview(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during pausePreview: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> resumePreview(int textureId) async {
    try {
      return await _nativeDataSource.resumePreview(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during resumePreview: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Stream<CameraImage> imageStream(int textureId) {
    return _nativeDataSource.imageStream.where((Map<dynamic, dynamic> event) => event['textureId'] == textureId).map((Map<dynamic, dynamic> event) {
      return CameraImage.fromJson(event);
    });
  }

  @override
  Future<void> startImageStream(int textureId) async {
    try {
      return await _nativeDataSource.startImageStream(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during startImageStream: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> stopImageStream(int textureId) async {
    try {
      return await _nativeDataSource.stopImageStream(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during stopImageStream: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<XFile> takePicture(int textureId) async {
    try {
      return XFile(await _nativeDataSource.takePicture(textureId));
    } on PlatformException catch (e) {
      if (e.code == 'CAPTURE_ERROR') {
        throw CameraUnknownException(e.message ?? 'Failed to capture image');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error during takePicture: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> startRecording(int textureId, {bool enableAudio = true}) async {
    try {
      return await _nativeDataSource.startRecording(textureId, enableAudio: enableAudio);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during startRecording: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> pauseRecording(int textureId) async {
    try {
      return await _nativeDataSource.pauseRecording(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during pauseRecording: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> resumeRecording(int textureId) async {
    try {
      return await _nativeDataSource.resumeRecording(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during resumeRecording: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<String> stopRecording(int textureId) async {
    try {
      return await _nativeDataSource.stopRecording(textureId);
    } on PlatformException catch (e) {
      if (e.code == 'RECORD_ERROR') {
        throw CameraUnknownException(e.message ?? 'Failed to stop video recording');
      } else {
        throw CameraUnknownException(e.message ?? 'Unexpected platform error during stopRecording: ${e.code}');
      }
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> stopStreaming(int textureId) async {
    try {
      return await _nativeDataSource.stopStreaming(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during stopStreaming: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> dispose(int textureId) async {
    try {
      return await _nativeDataSource.dispose(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during disposal: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }
}
