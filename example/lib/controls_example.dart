// example/lib/controls_example.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import 'controls/models/controls_state.dart';
import 'controls/notifiers/controls_notifier.dart';
import 'controls/widgets/controls_panel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ControlsApp());
}

class ControlsApp extends StatelessWidget {
  const ControlsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XCamera Controls',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7C9E8A),
          secondary: Color(0xFFA8C4B8),
          surface: Color(0xFF1E1E1E),
          surfaceContainer: Color(0xFF2A2A2A),
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          elevation: 0.0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF252525),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          elevation: 1.0,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFFE0E0E0), fontSize: 13.0),
          labelSmall: TextStyle(color: Color(0xFF9E9E9E), fontSize: 11.0),
        ),
      ),
      home: const ControlsExampleScreen(),
    );
  }
}

class ControlsExampleScreen extends StatefulWidget {
  const ControlsExampleScreen({super.key});

  @override
  State<ControlsExampleScreen> createState() => _ControlsExampleScreenState();
}

class _ControlsExampleScreenState extends State<ControlsExampleScreen> {
  late final ControlsNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ControlsNotifier();
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Camera Controls',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 16.0,
          ),
        ),
        actions: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF7C9E8A),
              borderRadius: BorderRadius.circular(6.0),
            ),
            margin: const EdgeInsets.only(right: 16.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 4.0,
            ),
            child: const Text(
              'V4L2',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<ControlsState>(
        valueListenable: _notifier,
        builder: (BuildContext context, ControlsState state, Widget? child) {
          if (state.isSwitching || !state.isInitialized || state.controller == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 16.0,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF7C9E8A),
                    ),
                  ),
                  Text(
                    state.statusMessage,
                    style: const TextStyle(
                      color: Color(0xFF7C9E8A),
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    color: Colors.black,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: (() {
                          if (state.controller!.value.previewSize != null) {
                            return state.controller!.value.previewSize!.width / state.controller!.value.previewSize!.height;
                          } else {
                            return 16 / 9;
                          }
                        })(),
                        child: CameraPreview(state.controller!),
                      ),
                    ),
                  ),
                ),
                // Controls panel (bottom half, scrollable).
                Expanded(
                  flex: 3,
                  child: ControlsPanel(
                    state: state,
                    notifier: _notifier,
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
