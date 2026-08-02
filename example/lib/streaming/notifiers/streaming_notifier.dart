// example/lib/streaming/notifiers/streaming_notifier.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/streaming_state.dart';

/// StateNotifier managing local camera streaming servers and IP camera client connections.
class StreamingNotifier extends ValueNotifier<StreamingState> {
  /// Creates a [StreamingNotifier], fetches local IP, and discovers local cameras.
  StreamingNotifier() : super(const StreamingState()) {
    _initLocalIp();
    _initLocalCameras();
  }

  /// Finds the local IPv4 address.
  Future<void> _initLocalIp() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            value = value.copyWith(localIp: addr.address);
            return;
          }
        }
      }
    } catch (_) {}
  }

  /// Discovers available local cameras and initializes the first camera.
  Future<void> _initLocalCameras() async {
    try {
      final List<CameraDescription> cameras = await availableCameras();
      if (cameras.isEmpty) {
        value = value.copyWith(localError: 'No physical cameras found');
        return;
      } else {
        value = value.copyWith(
          localCameras: cameras,
          selectedLocalCamera: cameras[0],
        );
        await initLocalController(cameras[0]);
      }
    } catch (e) {
      value = value.copyWith(localError: 'Error discovering cameras: $e');
    }
  }

  /// Initializes the local camera controller.
  Future<void> initLocalController(CameraDescription camera) async {
    if (value.isLocalSwitching) {
      return;
    } else {
      value = value.copyWith(
        isLocalSwitching: true,
        isLocalInitialized: false,
        selectedLocalCamera: camera,
      );

      try {
        if (value.localController != null) {
          await value.localController!.dispose();
        }
        final CameraController controller = CameraController(camera, ResolutionPreset.max);
        await controller.initialize();
        value = value.copyWith(
          localController: controller,
          isLocalInitialized: true,
          isLocalSwitching: false,
          localError: '',
        );
      } catch (e) {
        value = value.copyWith(
          localError: 'Failed to initialize local camera: $e',
          isLocalSwitching: false,
          isLocalInitialized: false,
          localController: null,
        );
      }
    }
  }

  /// Starts or stops the RTSP Stream Server.
  Future<void> toggleRtspServer(int port, String path) async {
    if (value.localController == null || !value.isLocalInitialized) {
      return;
    } else {
      try {
        if (value.isRtspServerRunning) {
          await value.localController!.stopRtspServer();
          value = value.copyWith(isRtspServerRunning: false);
        } else {
          await value.localController!.startRtspServer(port: port, path: path);
          value = value.copyWith(
            isRtspServerRunning: true,
            rtspPort: port,
            rtspPath: path,
          );
        }
      } catch (e) {
        rethrow;
      }
    }
  }

  /// Starts or stops the HTTP MJPEG Server.
  Future<void> toggleHttpServer(int port, String path) async {
    if (value.localController == null || !value.isLocalInitialized) {
      return;
    } else {
      try {
        if (value.isHttpServerRunning) {
          await value.localController!.stopHttpMjpegServer();
          value = value.copyWith(isHttpServerRunning: false);
        } else {
          await value.localController!.startHttpMjpegServer(port: port, path: path);
          value = value.copyWith(
            isHttpServerRunning: true,
            httpPort: port,
            httpPath: path,
          );
        }
      } catch (e) {
        rethrow;
      }
    }
  }

  /// Connects or disconnects the IP Camera stream.
  Future<void> toggleIpConnection(String url) async {
    if (value.isIpConnected) {
      value = value.copyWith(isIpConnected: false, ipError: '');
      if (value.ipController != null) {
        await value.ipController!.dispose();
      }
      value = value.copyWith(ipController: null);
    } else {
      value = value.copyWith(isIpConnecting: true, ipError: '', ipUrl: url);
      try {
        final CameraController controller = CameraController.ipCamera(url);
        await controller.initialize();
        value = value.copyWith(
          ipController: controller,
          isIpConnected: true,
          isIpConnecting: false,
        );
      } catch (e) {
        value = value.copyWith(
          ipError: 'Failed to connect: $e',
          isIpConnecting: false,
          isIpConnected: false,
          ipController: null,
        );
      }
    }
  }

  @override
  void dispose() {
    value.localController?.dispose();
    value.ipController?.dispose();
    super.dispose();
  }
}
