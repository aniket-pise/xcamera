// test/domain/entities/performance_metrics_test.dart

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  group('PerformanceMetrics', () {
    test('fromJson decodes data correctly', () {
      final json = {
        'textureId': 42,
        'fps': 30.5,
        'latencyMs': 5.2,
        'bitrateKbps': 1500,
        'droppedFrames': 2,
        'frameWidth': 1920,
        'frameHeight': 1080,
      };
      final metrics = PerformanceMetrics.fromJson(json);

      expect(metrics.textureId, 42);
      expect(metrics.fps, 30.5);
      expect(metrics.latencyMs, 5.2);
      expect(metrics.bitrateKbps, 1500);
      expect(metrics.droppedFrames, 2);
      expect(metrics.frameWidth, 1920);
      expect(metrics.frameHeight, 1080);
    });

    test('toJson serializes correctly', () {
      const metrics = PerformanceMetrics(
        textureId: 42,
        fps: 30.5,
        latencyMs: 5.2,
        bitrateKbps: 1500,
        droppedFrames: 2,
        frameWidth: 1920,
        frameHeight: 1080,
      );
      final json = metrics.toJson();

      expect(json['textureId'], 42);
      expect(json['fps'], 30.5);
      expect(json['latencyMs'], 5.2);
      expect(json['bitrateKbps'], 1500);
      expect(json['droppedFrames'], 2);
      expect(json['frameWidth'], 1920);
      expect(json['frameHeight'], 1080);
    });

    test('toString returns valid JSON string', () {
      const metrics = PerformanceMetrics(
        textureId: 42,
        fps: 30.5,
        latencyMs: 5.2,
        bitrateKbps: 1500,
        droppedFrames: 2,
        frameWidth: 1920,
        frameHeight: 1080,
      );
      final str = metrics.toString();
      final decoded = jsonDecode(str);

      expect(decoded['textureId'], 42);
      expect(decoded['fps'], 30.5);
      expect(decoded['latencyMs'], 5.2);
      expect(decoded['bitrateKbps'], 1500);
      expect(decoded['droppedFrames'], 2);
      expect(decoded['frameWidth'], 1920);
      expect(decoded['frameHeight'], 1080);
    });

    test('equality checks are correct', () {
      const metrics1 = PerformanceMetrics(
        textureId: 42,
        fps: 30.5,
        latencyMs: 5.2,
        bitrateKbps: 1500,
        droppedFrames: 2,
        frameWidth: 1920,
        frameHeight: 1080,
      );
      const metrics2 = PerformanceMetrics(
        textureId: 42,
        fps: 30.5,
        latencyMs: 5.2,
        bitrateKbps: 1500,
        droppedFrames: 2,
        frameWidth: 1920,
        frameHeight: 1080,
      );
      const metrics3 = PerformanceMetrics(
        textureId: 42,
        fps: 15.0,
        latencyMs: 12.0,
        bitrateKbps: 800,
        droppedFrames: 20,
        frameWidth: 1280,
        frameHeight: 720,
      );

      expect(metrics1, metrics2);
      expect(metrics1, isNot(metrics3));
    });
  });
}
