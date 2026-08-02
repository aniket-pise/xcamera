// test/application/use_cases/fake_camera_repository.dart

import 'dart:ui';

import 'package:xcamera/xcamera.dart';

const camera = CameraDescription(
  index: 0,
  node: '/dev/video0',
  name: 'Integrated Camera',
  driver: 'uvcvideo',
  driverVersion: '5.15.0',
  driverCapabilityBitmask: 1,
  driverCapabilities: {},
  deviceCapabilityBitmask: 1,
  deviceCapabilities: {},
  busInfo: 'usb-1',
);

class FakeCameraRepository implements CameraRepository {
  final Object? Function(String method, Map<String, dynamic> args)? onCall;

  FakeCameraRepository({this.onCall});

  @override
  Future<List<CameraDescription>> getAvailableCameras() async {
    return (onCall?.call('getAvailableCameras', {}) as List?)?.cast<CameraDescription>() ?? [];
  }

  @override
  Future<List<VideoFormat>> getSupportedFormats(CameraDescription camera) async {
    return (onCall?.call('getSupportedFormats', {'camera': camera}) as List?)?.cast<VideoFormat>() ?? [];
  }

  @override
  Future<List<FrameSize>> enumerateFrameSizes({
    required String deviceNode,
    required int pixelFormatBitmask,
    bool deepScan = false,
  }) async {
    return (onCall?.call('enumerateFrameSizes', {
                  'deviceNode': deviceNode,
                  'pixelFormatBitmask': pixelFormatBitmask,
                  'deepScan': deepScan,
                })
                as List?)
            ?.cast<FrameSize>() ??
        [];
  }

  @override
  Future<List<FrameInterval>> enumerateFrameIntervals({
    required String deviceNode,
    required int pixelFormatBitmask,
    required Size frameSize,
  }) async {
    return (onCall?.call('enumerateFrameIntervals', {
                  'deviceNode': deviceNode,
                  'pixelFormatBitmask': pixelFormatBitmask,
                  'frameSize': frameSize,
                })
                as List?)
            ?.cast<FrameInterval>() ??
        [];
  }

  @override
  Future<int> initialize(CameraDescription camera) async {
    return onCall?.call('initialize', {'camera': camera}) as int? ?? 0;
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
  Future<XFile> takePicture(int textureId) async {
    return onCall?.call('takePicture', {'textureId': textureId}) as XFile? ?? XFile('');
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
  Stream<CameraImage> imageStream(int textureId) {
    onCall?.call('imageStream', {'textureId': textureId});
    return const Stream<CameraImage>.empty();
  }

  @override
  Future<List<V4L2Control>> getSupportedControls(String deviceNode) async {
    return (onCall?.call('getSupportedControls', {'deviceNode': deviceNode}) as List?)?.cast<V4L2Control>() ?? [];
  }

  @override
  Future<bool> setControl({
    required String deviceNode,
    required int controlId,
    required int value,
  }) async {
    return onCall?.call('setControl', {
              'deviceNode': deviceNode,
              'controlId': controlId,
              'value': value,
            })
            as bool? ??
        true;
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
  Stream<DeviceConnection> get deviceConnections => const Stream<DeviceConnection>.empty();

  @override
  Future<PerformanceMetrics> getPerformanceMetrics(int textureId) async {
    return onCall?.call('getPerformanceMetrics', {'textureId': textureId}) as PerformanceMetrics? ??
        const PerformanceMetrics(
          textureId: 0,
          fps: 30.0,
          latencyMs: 5.0,
          bitrateKbps: 2000,
          droppedFrames: 0,
          frameWidth: 1280,
          frameHeight: 720,
        );
  }

  @override
  Future<XFile> savePreRollVideo({
    required int textureId,
    required String outputPath,
    required Duration duration,
  }) async {
    onCall?.call('savePreRollVideo', {
      'textureId': textureId,
      'outputPath': outputPath,
      'duration': duration,
    });
    return XFile(outputPath);
  }

  @override
  Stream<MotionSnapshot> get motionSnapshots {
    onCall?.call('motionSnapshots', {});
    return const Stream<MotionSnapshot>.empty();
  }

  @override
  Future<void> startMotionDetection({required int textureId, int threshold = 25}) async {
    onCall?.call('startMotionDetection', {
      'textureId': textureId,
      'threshold': threshold,
    });
  }

  @override
  Future<void> stopMotionDetection({required int textureId}) async {
    onCall?.call('stopMotionDetection', {'textureId': textureId});
  }

  @override
  Future<bool> startVirtualCamera({required int textureId, required String deviceNode}) async {
    return onCall?.call('startVirtualCamera', {
              'textureId': textureId,
              'deviceNode': deviceNode,
            })
            as bool? ??
        true;
  }

  @override
  Future<void> stopVirtualCamera({required int textureId}) async {
    onCall?.call('stopVirtualCamera', {'textureId': textureId});
  }

  @override
  Future<void> setWatermarkConfig({
    required int textureId,
    required String text,
    required bool enableTimestamp,
  }) async {
    onCall?.call('setWatermarkConfig', {
      'textureId': textureId,
      'text': text,
      'enableTimestamp': enableTimestamp,
    });
  }

  @override
  Future<void> setDigitalZoom({
    required int textureId,
    required double zoom,
    required double panX,
    required double panY,
  }) async {
    onCall?.call('setDigitalZoom', {
      'textureId': textureId,
      'zoom': zoom,
      'panX': panX,
      'panY': panY,
    });
  }

  @override
  Future<void> setCameraAssistOverlays({
    required int textureId,
    required bool focusPeaking,
    required bool zebraStripes,
  }) async {
    onCall?.call('setCameraAssistOverlays', {
      'textureId': textureId,
      'focusPeaking': focusPeaking,
      'zebraStripes': zebraStripes,
    });
  }

  @override
  Future<void> setNightVision({required int textureId, required bool enable}) async {
    onCall?.call('setNightVision', {
      'textureId': textureId,
      'enable': enable,
    });
  }

  @override
  Future<void> setChromaKey({required int textureId, required bool enable}) async {
    onCall?.call('setChromaKey', {
      'textureId': textureId,
      'enable': enable,
    });
  }

  @override
  Future<void> setFisheyeCorrection({required int textureId, required bool enable}) async {
    onCall?.call('setFisheyeCorrection', {
      'textureId': textureId,
      'enable': enable,
    });
  }

  @override
  Future<int> exportDmaBuf({required int textureId, required int bufferIndex}) async {
    return onCall?.call('exportDmaBuf', {
              'textureId': textureId,
              'bufferIndex': bufferIndex,
            })
            as int? ??
        42;
  }

  @override
  Future<void> startRtspServer({required int textureId, required int port, required String path}) async {
    onCall?.call('startRtspServer', {
      'textureId': textureId,
      'port': port,
      'path': path,
    });
  }

  @override
  Future<void> stopRtspServer({required int textureId}) async {
    onCall?.call('stopRtspServer', {'textureId': textureId});
  }

  @override
  Future<void> startHttpMjpegServer({required int textureId, required int port, required String path}) async {
    onCall?.call('startHttpMjpegServer', {
      'textureId': textureId,
      'port': port,
      'path': path,
    });
  }

  @override
  Future<void> stopHttpMjpegServer({required int textureId}) async {
    onCall?.call('stopHttpMjpegServer', {'textureId': textureId});
  }
}
