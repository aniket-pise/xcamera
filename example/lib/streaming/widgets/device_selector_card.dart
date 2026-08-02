// example/lib/streaming/widgets/device_selector_card.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/streaming_state.dart';
import '../notifiers/streaming_notifier.dart';

class DeviceSelectorCard extends StatelessWidget {
  final StreamingState state;
  final StreamingNotifier notifier;

  const DeviceSelectorCard({
    super.key,
    required this.state,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8.0,
          children: [
            const Text(
              'Select Camera Device',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.0,
              ),
            ),
            DropdownButton<CameraDescription>(
              value: state.selectedLocalCamera,
              isExpanded: true,
              dropdownColor: const Color(0xFF252525),
              items: state.localCameras.map((camera) {
                return DropdownMenuItem(
                  value: camera,
                  child: Text(camera.name),
                );
              }).toList(),
              onChanged: (camera) async {
                if (camera != null && camera != state.selectedLocalCamera) {
                  await notifier.initLocalController(camera);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
