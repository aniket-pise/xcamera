// lib/src/domain/entities/performance_metrics.dart

import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Represents performance metrics for a camera stream.
///
/// This entity captures real-time performance data for a camera stream,
/// including frame rate, latency, bitrate, dropped frames, and frame
/// dimensions. These metrics are useful for:
/// - Monitoring stream health and quality
/// - Debugging performance issues
/// - Adaptive bitrate control
/// - User-facing performance indicators
class PerformanceMetrics extends Equatable {
  /// The texture ID associated with the camera stream.
  ///
  /// This identifies which camera stream the metrics belong to.
  final int textureId;

  /// Current frames per second (FPS) of the stream.
  ///
  /// This value represents the actual frame rate being delivered,
  /// which may differ from the requested frame rate.
  final double fps;

  /// End-to-end latency in milliseconds.
  ///
  /// This measures the time from frame capture to display, including
  /// processing, encoding, and rendering delays.
  final double latencyMs;

  /// Current bitrate in kilobits per second.
  ///
  /// This represents the data rate of the encoded video stream,
  /// applicable during recording or streaming.
  final int bitrateKbps;

  /// Number of dropped frames since streaming started.
  ///
  /// Frames may be dropped due to processing bottlenecks, network
  /// issues, or resource constraints.
  final int droppedFrames;

  /// Width of the video frame in pixels.
  final int frameWidth;

  /// Height of the video frame in pixels.
  final int frameHeight;

  /// Creates a [PerformanceMetrics] instance.
  ///
  /// Parameters:
  /// - [textureId]: The texture ID for the camera stream.
  /// - [fps]: Current frames per second.
  /// - [latencyMs]: End-to-end latency in milliseconds.
  /// - [bitrateKbps]: Current bitrate in kilobits per second.
  /// - [droppedFrames]: Number of dropped frames.
  /// - [frameWidth]: Frame width in pixels.
  /// - [frameHeight]: Frame height in pixels.
  const PerformanceMetrics({
    required this.textureId,
    required this.fps,
    required this.latencyMs,
    required this.bitrateKbps,
    required this.droppedFrames,
    required this.frameWidth,
    required this.frameHeight,
  });

  /// Creates a [PerformanceMetrics] from a JSON map received from the platform.
  ///
  /// This factory constructor parses the raw performance data from the
  /// platform into a typed [PerformanceMetrics] entity.
  ///
  /// Parameters:
  /// - [json]: The raw map containing performance metrics data.
  ///
  /// Returns a [PerformanceMetrics] instance populated with the data.
  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      textureId: json['textureId'] as int? ?? -1,
      fps: (json['fps'] as num? ?? 0.0).toDouble(),
      latencyMs: (json['latencyMs'] as num? ?? 0.0).toDouble(),
      bitrateKbps: json['bitrateKbps'] as int? ?? 0,
      droppedFrames: json['droppedFrames'] as int? ?? 0,
      frameWidth: json['frameWidth'] as int? ?? 0,
      frameHeight: json['frameHeight'] as int? ?? 0,
    );
  }

  /// Converts this [PerformanceMetrics] to a JSON map.
  ///
  /// Returns a map containing all performance metrics data for platform
  /// communication or persistence.
  Map<String, dynamic> toJson() {
    return {
      'textureId': textureId,
      'fps': fps,
      'latencyMs': latencyMs,
      'bitrateKbps': bitrateKbps,
      'droppedFrames': droppedFrames,
      'frameWidth': frameWidth,
      'frameHeight': frameHeight,
    };
  }

  @override
  bool? get stringify => true;

  @override
  String toString() {
    return jsonEncode({
      'textureId': textureId,
      'fps': fps,
      'latencyMs': latencyMs,
      'bitrateKbps': bitrateKbps,
      'droppedFrames': droppedFrames,
      'frameWidth': frameWidth,
      'frameHeight': frameHeight,
    });
  }

  @override
  List<Object?> get props => [
    textureId,
    fps,
    latencyMs,
    bitrateKbps,
    droppedFrames,
    frameWidth,
    frameHeight,
  ];
}
