// lib/src/data/repositories/camera_repository_impl.dart

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:cross_file/cross_file.dart';

import '../../core/errors/camera_exception.dart';
import '../../domain/entities/camera_description.dart';
import '../../domain/entities/device_connection.dart';
import '../../domain/entities/motion_snapshot.dart';
import '../../domain/entities/performance_metrics.dart';
import '../../domain/entities/camera_image.dart';
import '../../domain/entities/v4l2_control.dart';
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
      final List<Map<String, dynamic>> rawSizes = await _nativeDataSource.enumerateFrameSizes(
        deviceNode: deviceNode,
        pixelFormatBitmask: pixelFormatBitmask,
      );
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
  Future<List<V4L2Control>> getSupportedControls(String deviceNode) async {
    try {
      return await _nativeDataSource.getSupportedControls(deviceNode).then((List<Map<String, dynamic>> response) {
        return response.map((map) => V4L2Control.fromJson(map)).toList();
      });
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to get supported controls: ${e.code}');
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
  Future<void> dispose(int textureId) async {
    try {
      return await _nativeDataSource.dispose(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Unexpected platform error during disposal: ${e.code}');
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
  Stream<CameraImage> imageStream(int textureId) {
    return _nativeDataSource.imageStream.where((Map<dynamic, dynamic> event) => event['textureId'] == textureId).map((Map<dynamic, dynamic> event) {
      return CameraImage.fromJson(event);
    });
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
  Future<XFile> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required Duration duration,
  }) async {
    try {
      final String response = await _nativeDataSource.savePreRollVideo(
        textureId: textureId,
        outputPath: outputPath,
        durationSeconds: duration.inSeconds,
      );

      if (response.isEmpty) {
        throw const CameraUnknownException('Failed to save pre-roll video');
      } else {
        return XFile(response);
      }
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to save pre-roll video: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<bool> setControl({
    required String deviceNode,
    required int controlId,
    required int value,
  }) async {
    try {
      return await _nativeDataSource.setControl(
        node: deviceNode,
        controlId: controlId,
        value: value,
      );
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set control: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setRotationAndMirror({
    required int textureId,
    required int rotation,
    required bool mirror,
  }) async {
    try {
      return await _nativeDataSource.setRotationAndMirror(
        textureId: textureId,
        rotation: rotation,
        mirror: mirror,
      );
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set rotation and mirror: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setDigitalZoom({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  }) async {
    try {
      return await _nativeDataSource.setDigitalZoom(
        textureId: textureId,
        zoom: zoom,
        panX: panX,
        panY: panY,
      );
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set digital zoom: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setWatermarkConfig({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  }) async {
    try {
      return await _nativeDataSource.setWatermarkConfig(
        textureId: textureId,
        text: text,
        enableTimestamp: enableTimestamp,
      );
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set watermark config: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setCameraAssistOverlays({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  }) async {
    try {
      return await _nativeDataSource.setCameraAssistOverlays(
        textureId: textureId,
        focusPeaking: focusPeaking,
        zebraStripes: zebraStripes,
      );
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set assist overlays: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setNightVision({required int textureId, required bool enable}) async {
    try {
      return await _nativeDataSource.setNightVision(textureId: textureId, enable: enable);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set night vision: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setChromaKey({required int textureId, required bool enable}) async {
    try {
      return await _nativeDataSource.setChromaKey(textureId: textureId, enable: enable);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set chroma key: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> setFisheyeCorrection({required int textureId, required bool enable}) async {
    try {
      return await _nativeDataSource.setFisheyeCorrection(textureId: textureId, enable: enable);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to set fisheye correction: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> startMotionDetection({required int textureId, int threshold = 25}) async {
    try {
      return await _nativeDataSource.startMotionDetection(textureId: textureId, threshold: threshold);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to start motion detection: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> stopMotionDetection({required int textureId}) async {
    try {
      return await _nativeDataSource.stopMotionDetection(textureId: textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to stop motion detection: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Stream<MotionSnapshot> get motionSnapshots {
    return _nativeDataSource.motionEventsStream.map((json) => MotionSnapshot.fromJson(json));
  }

  @override
  Future<bool> startVirtualCamera({required int textureId, required String deviceNode}) async {
    try {
      return await _nativeDataSource.startVirtualCamera(textureId: textureId, deviceNode: deviceNode);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to start virtual camera: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> stopVirtualCamera({required int textureId}) async {
    try {
      return await _nativeDataSource.stopVirtualCamera(textureId: textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to stop virtual camera: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<PerformanceMetrics> getPerformanceMetrics(int textureId) async {
    try {
      return await _nativeDataSource.getPerformanceMetrics(textureId).then((Map<String, dynamic> response) {
        return PerformanceMetrics.fromJson(response);
      });
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to get metrics: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Stream<DeviceConnection> get deviceConnections {
    return _nativeDataSource.deviceEventsStream.map((event) => DeviceConnection.fromJson(event));
  }

  @override
  Future<int> exportDmaBuf({required int textureId, required int bufferIndex}) async {
    try {
      return await _nativeDataSource.exportDmaBuf(textureId: textureId, bufferIndex: bufferIndex);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to export DMA-BUF: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> startRtspServer({
    required int textureId,
    required int port,
    required String path,
  }) async {
    try {
      await _nativeDataSource.startRtspServer(textureId, port, path);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to start RTSP server: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> stopRtspServer({required int textureId}) async {
    try {
      await _nativeDataSource.stopRtspServer(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to stop RTSP server: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> startHttpMjpegServer({
    required int textureId,
    required int port,
    required String path,
  }) async {
    try {
      await _nativeDataSource.startHttpMjpegServer(textureId, port, path);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to start HTTP MJPEG server: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }

  @override
  Future<void> stopHttpMjpegServer({required int textureId}) async {
    try {
      await _nativeDataSource.stopHttpMjpegServer(textureId);
    } on PlatformException catch (e) {
      throw CameraUnknownException(e.message ?? 'Failed to stop HTTP MJPEG server: ${e.code}');
    } catch (e) {
      throw CameraUnknownException(e.toString());
    }
  }
}
