// example/lib/controls/widgets/control_slider_tile.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

class ControlSliderTile extends StatelessWidget {
  final V4L2Control control;
  final ValueChanged<int> onChanged;
  final VoidCallback onReset;

  const ControlSliderTile({
    super.key,
    required this.control,
    required this.onChanged,
    required this.onReset,
  });

  static const int _flagDisabled = 0x0001;

  bool get _isDisabled => (control.flags & _flagDisabled) != 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  control.name,
                  style: TextStyle(
                    color: _isDisabled ? const Color(0xFF666666) : const Color(0xFFE0E0E0),
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${control.currentValue}',
                style: TextStyle(
                  color: _isDisabled ? const Color(0xFF666666) : const Color(0xFF7C9E8A),
                  fontSize: 13.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8.0),
              if (control.currentValue != control.defaultValue && !_isDisabled)
                SizedBox(
                  width: 28.0,
                  height: 28.0,
                  child: IconButton(
                    onPressed: onReset,
                    padding: EdgeInsets.zero,
                    iconSize: 16.0,
                    tooltip: 'Reset to default (${control.defaultValue})',
                    icon: const Icon(
                      Icons.restart_alt,
                      color: Color(0xFFA8C4B8),
                    ),
                  ),
                )
              else
                const SizedBox(width: 28.0),
            ],
          ),
          const SizedBox(height: 4.0),
          if (_isDisabled) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                'Control disabled by driver',
                style: TextStyle(
                  color: Color(0xFF666666),
                  fontSize: 11.0,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ] else ...[
            if (control.type == 2) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Text(
                      control.currentValue != 0 ? 'Enabled' : 'Disabled',
                      style: TextStyle(
                        color: control.currentValue != 0 ? const Color(0xFF7C9E8A) : const Color(0xFF9E9E9E),
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: control.currentValue != 0,
                      activeThumbColor: const Color(0xFF7C9E8A),
                      activeTrackColor: const Color(0xFF7C9E8A).withValues(alpha: 0.5),
                      inactiveThumbColor: const Color(0xFF9E9E9E),
                      inactiveTrackColor: const Color(0xFF3A3A3A),
                      onChanged: (bool newValue) {
                        onChanged(newValue ? 1 : 0);
                      },
                    ),
                  ],
                ),
              ),
            ] else if (control.type == 3) ...[
              (() {
                final List<int> menuValues = [];
                for (int i = control.minimum; i <= control.maximum; i += (control.step > 0 ? control.step : 1)) {
                  menuValues.add(i);
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: DropdownButton<int>(
                    value: menuValues.contains(control.currentValue) ? control.currentValue : menuValues.first,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF2A2A2A),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.0,
                    ),
                    underline: Container(
                      height: 2.0,
                      color: const Color(0xFF7C9E8A),
                    ),
                    items: menuValues.map((int menuValue) {
                      return DropdownMenuItem<int>(
                        value: menuValue,
                        child: Text(
                          'Option $menuValue',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (int? newValue) {
                      if (newValue != null) {
                        onChanged(newValue);
                      }
                    },
                  ),
                );
              })(),
            ] else ...[
              (() {
                final int step = control.step > 0 ? control.step : 1;
                final int divisions = ((control.maximum - control.minimum) / step).round();
                return SliderTheme(
                  data: const SliderThemeData(
                    activeTrackColor: Color(0xFF7C9E8A),
                    inactiveTrackColor: Color(0xFF3A3A3A),
                    thumbColor: Color(0xFFA8C4B8),
                    overlayColor: Color(0x297C9E8A),
                    trackHeight: 3.0,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7.0),
                  ),
                  child: Slider(
                    value: control.currentValue.toDouble().clamp(
                      control.minimum.toDouble(),
                      control.maximum.toDouble(),
                    ),
                    min: control.minimum.toDouble(),
                    max: control.maximum.toDouble(),
                    divisions: divisions > 0 ? divisions : null,
                    onChanged: (double newValue) {
                      final int snapped = ((newValue - control.minimum) / step).round() * step + control.minimum;
                      onChanged(snapped.clamp(control.minimum, control.maximum));
                    },
                  ),
                );
              })(),
            ],
          ],
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Row(
              children: [
                Text(
                  'min: ${control.minimum}',
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 10.0,
                  ),
                ),
                const Spacer(),
                Text(
                  'default: ${control.defaultValue}',
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 10.0,
                  ),
                ),
                const Spacer(),
                Text(
                  'max: ${control.maximum}',
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 10.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
