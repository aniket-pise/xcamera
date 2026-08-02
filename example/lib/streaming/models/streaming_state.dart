// example/lib/streaming/models/streaming_state.dart

import 'package:xcamera/xcamera.dart';

/// Immutable state for the camera streaming & client feature.
///
/// This state class encapsulates the runtime state of the streaming
/// example, including local cameras initialization, RTSP/HTTP server
/// status, and IP camera client connections.
class StreamingState {
  /// Whether the local camera has been initialized.
  final bool isLocalInitialized;

  /// Whether a local camera switch is in progress.
  final bool isLocalSwitching;

  /// Human-readable error for local camera operations.
  final String localError;

  /// Local IP address of the device.
  final String localIp;

  /// Active local camera controller.
  final CameraController? localController;

  /// List of discovered local cameras.
  final List<CameraDescription> localCameras;

  /// Currently selected local camera.
  final CameraDescription? selectedLocalCamera;

  /// Whether the RTSP server is running.
  final bool isRtspServerRunning;

  /// Port for the RTSP server.
  final int rtspPort;

  /// Path for the RTSP server.
  final String rtspPath;

  /// Whether the HTTP server is running.
  final bool isHttpServerRunning;

  /// Port for the HTTP server.
  final int httpPort;

  /// Path for the HTTP server.
  final String httpPath;

  /// Active IP camera client controller.
  final CameraController? ipController;

  /// Whether the IP camera client is connected.
  final bool isIpConnected;

  /// Whether the IP camera client is currently connecting.
  final bool isIpConnecting;

  /// Human-readable error for IP camera operations.
  final String ipError;

  /// URL of the IP camera.
  final String ipUrl;

  /// Creates a [StreamingState] instance with default or provided values.
  const StreamingState({
    this.isLocalInitialized = false,
    this.isLocalSwitching = false,
    this.localError = '',
    this.localIp = '127.0.0.1',
    this.localController,
    this.localCameras = const [],
    this.selectedLocalCamera,
    this.isRtspServerRunning = false,
    this.rtspPort = 8554,
    this.rtspPath = '/live',
    this.isHttpServerRunning = false,
    this.httpPort = 8080,
    this.httpPath = '/stream',
    this.ipController,
    this.isIpConnected = false,
    this.isIpConnecting = false,
    this.ipError = '',
    this.ipUrl = 'rtsp://127.0.0.1:8554/live',
  });

  /// Creates a copy of this [StreamingState] with specific fields replaced.
  StreamingState copyWith({
    bool? isLocalInitialized,
    bool? isLocalSwitching,
    String? localError,
    String? localIp,
    CameraController? localController,
    List<CameraDescription>? localCameras,
    CameraDescription? selectedLocalCamera,
    bool? isRtspServerRunning,
    int? rtspPort,
    String? rtspPath,
    bool? isHttpServerRunning,
    int? httpPort,
    String? httpPath,
    CameraController? ipController,
    bool? isIpConnected,
    bool? isIpConnecting,
    String? ipError,
    String? ipUrl,
  }) {
    return StreamingState(
      isLocalInitialized: isLocalInitialized ?? this.isLocalInitialized,
      isLocalSwitching: isLocalSwitching ?? this.isLocalSwitching,
      localError: localError ?? this.localError,
      localIp: localIp ?? this.localIp,
      localController: localController ?? this.localController,
      localCameras: localCameras ?? this.localCameras,
      selectedLocalCamera: selectedLocalCamera ?? this.selectedLocalCamera,
      isRtspServerRunning: isRtspServerRunning ?? this.isRtspServerRunning,
      rtspPort: rtspPort ?? this.rtspPort,
      rtspPath: rtspPath ?? this.rtspPath,
      isHttpServerRunning: isHttpServerRunning ?? this.isHttpServerRunning,
      httpPort: httpPort ?? this.httpPort,
      httpPath: httpPath ?? this.httpPath,
      ipController: ipController ?? this.ipController,
      isIpConnected: isIpConnected ?? this.isIpConnected,
      isIpConnecting: isIpConnecting ?? this.isIpConnecting,
      ipError: ipError ?? this.ipError,
      ipUrl: ipUrl ?? this.ipUrl,
    );
  }
}
