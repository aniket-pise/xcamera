// example/lib/face_detection/widgets/telemetry_panel.dart

import 'package:flutter/material.dart';

import '../models/face_detection_state.dart';

import 'metric_tile.dart';

class TelemetryPanel extends StatelessWidget {
  final FaceDetectionState state;

  const TelemetryPanel(
    this.state, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(
          top: BorderSide(
            color: Colors.black54,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          MetricTile(
            label: 'FPS',
            value: '${state.fps.toStringAsFixed(1)} fps',
            icon: Icons.speed,
            color: const Color(0xFF7C9E8A),
          ),
          MetricTile(
            label: 'Inference',
            value: '${state.lastInferenceMs.toStringAsFixed(1)} ms',
            icon: Icons.timer,
            color: const Color(0xFFA8C4B8),
          ),
          MetricTile(
            label: 'Faces',
            value: '${state.detectedFaces.length}',
            icon: Icons.face,
            color: const Color(0xFF7C9E8A),
          ),
          MetricTile(
            label: 'Frames',
            value: '${state.frameCount}',
            icon: Icons.video_library,
            color: const Color(0xFFE0E0E0),
          ),
        ],
      ),
    );
  }
}
