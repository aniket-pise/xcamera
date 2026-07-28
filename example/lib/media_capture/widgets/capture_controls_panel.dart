// example/lib/media_capture/widgets/capture_controls_panel.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/media_capture_state.dart';
import '../notifiers/media_capture_notifier.dart';

class CaptureControlsPanel extends StatelessWidget {
  final MediaCaptureState state;
  final MediaCaptureNotifier notifier;

  const CaptureControlsPanel({
    super.key,
    required this.state,
    required this.notifier,
  });

  String _formatDuration(int seconds) {
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(
          top: BorderSide(
            color: Colors.black54,
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12.0,
        children: [
          Row(
            spacing: 16.0,
            children: [
              Expanded(
                child: DropdownButton<CameraDescription>(
                  dropdownColor: const Color(0xFF252525),
                  isExpanded: true,
                  value: state.selectedCamera,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.0,
                  ),
                  underline: Container(
                    height: 2.0,
                    color: const Color(0xFF7C9E8A),
                  ),
                  items: state.availableCameras.map((CameraDescription camera) {
                    return DropdownMenuItem<CameraDescription>(
                      value: camera,
                      child: Text(
                        camera.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (CameraDescription? camera) {
                    if (camera != null && camera != state.selectedCamera) {
                      notifier.selectCamera(camera);
                    }
                  },
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: state.isInitialized ? const Color(0xFF7C9E8A) : Colors.grey[800],
                  borderRadius: BorderRadius.circular(6.0),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                child: Text(
                  state.isRecordingVideo ? 'REC ${_formatDuration(state.recordingDurationSeconds)}' : (state.isInitialized ? 'READY' : 'OFF'),
                  style: const TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            spacing: 12.0,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: state.isInitialized && !state.isRecordingVideo ? () async => await notifier.takePicture() : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A2A2A),
                    foregroundColor: const Color(0xFF7C9E8A),
                    side: const BorderSide(color: Color(0xFF7C9E8A), width: 1.0),
                  ),
                  icon: const Icon(Icons.camera_alt, size: 18.0),
                  label: const Text('Take Photo'),
                ),
              ),
              if (!state.isRecordingVideo) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: state.isInitialized ? () async => await notifier.startVideoRecording() : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C9E8A),
                      foregroundColor: Colors.black,
                    ),
                    icon: const Icon(Icons.videocam, size: 18.0),
                    label: const Text('Record Video'),
                  ),
                ),
              ] else ...[
                IconButton(
                  onPressed: () async {
                    if (state.isRecordingPaused) {
                      await notifier.resumeVideoRecording();
                    } else {
                      await notifier.pauseVideoRecording();
                    }
                  },
                  tooltip: state.isRecordingPaused ? 'Resume Recording' : 'Pause Recording',
                  icon: Icon(
                    state.isRecordingPaused ? Icons.play_arrow : Icons.pause,
                    color: const Color(0xFFA8C4B8),
                  ),
                ),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async => await notifier.stopVideoRecording(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.stop, size: 18.0),
                    label: const Text('Stop Video'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
