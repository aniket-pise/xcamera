// example/lib/controls/widgets/controls_panel.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/controls_state.dart';
import '../notifiers/controls_notifier.dart';

import 'control_slider_tile.dart';

class ControlsPanel extends StatelessWidget {
  final ControlsState state;
  final ControlsNotifier notifier;

  const ControlsPanel({
    super.key,
    required this.state,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0.0),
            child: Row(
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
                    state.isInitialized ? '${state.controls.length} CONTROLS' : 'OFF',
                    style: const TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
            child: Row(
              children: [
                const Icon(
                  Icons.tune,
                  size: 16.0,
                  color: Color(0xFFA8C4B8),
                ),
                const SizedBox(width: 8.0),
                const Text(
                  'Camera Controls',
                  style: TextStyle(
                    color: Color(0xFFE0E0E0),
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (state.controls.isNotEmpty && !state.isLoadingControls) ...[
                  TextButton.icon(
                    onPressed: () async => await notifier.resetAllControls(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFA8C4B8),
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      minimumSize: const Size(0.0, 32.0),
                      textStyle: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.restart_alt, size: 16.0),
                    label: const Text('Reset All'),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: (() {
              if (state.isLoadingControls) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7C9E8A)),
                      strokeWidth: 2.0,
                    ),
                  ),
                );
              } else if (state.controls.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8.0,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Color(0xFF666666),
                          size: 32.0,
                        ),
                        Text(
                          'No controls available',
                          style: TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 13.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: state.controls.length,
                  itemBuilder: (BuildContext context, int index) {
                    final V4L2Control control = state.controls[index];
                    return ControlSliderTile(
                      control: control,
                      onChanged: (int newValue) {
                        notifier.setControlValue(control.id, newValue);
                      },
                      onReset: () {
                        notifier.resetControl(control);
                      },
                    );
                  },
                );
              }
            })(),
          ),
        ],
      ),
    );
  }
}
