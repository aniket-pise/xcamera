// example/lib/media_capture_example.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import 'media_capture/models/media_capture_state.dart';
import 'media_capture/notifiers/media_capture_notifier.dart';
import 'media_capture/widgets/capture_controls_panel.dart';
import 'media_capture/widgets/captured_media_preview.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MediaCaptureApp());
}

class MediaCaptureApp extends StatelessWidget {
  const MediaCaptureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XCamera Photo & Video Capture',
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
      home: const MediaCaptureExampleScreen(),
    );
  }
}

class MediaCaptureExampleScreen extends StatefulWidget {
  const MediaCaptureExampleScreen({super.key});

  @override
  State<MediaCaptureExampleScreen> createState() => _MediaCaptureExampleScreenState();
}

class _MediaCaptureExampleScreenState extends State<MediaCaptureExampleScreen> {
  late final MediaCaptureNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = MediaCaptureNotifier();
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
          'Photo & Video Capture',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 16.0,
          ),
        ),
      ),
      body: ValueListenableBuilder<MediaCaptureState>(
        valueListenable: _notifier,
        builder: (BuildContext context, MediaCaptureState state, Widget? child) {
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
                CapturedMediaPreview(state),
                CaptureControlsPanel(
                  state: state,
                  notifier: _notifier,
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
