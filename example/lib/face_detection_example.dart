// example/lib/face_detection_example.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import 'face_detection/models/face_detection_state.dart';
import 'face_detection/notifiers/face_detection_notifier.dart';
import 'face_detection/widgets/face_overlay_painter.dart';
import 'face_detection/widgets/telemetry_panel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FaceDetectionApp());
}

class FaceDetectionApp extends StatelessWidget {
  const FaceDetectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XCamera Face Detection',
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
      home: const FaceDetectionExampleScreen(),
    );
  }
}

class FaceDetectionExampleScreen extends StatefulWidget {
  const FaceDetectionExampleScreen({super.key});

  @override
  State<FaceDetectionExampleScreen> createState() => _FaceDetectionExampleScreenState();
}

class _FaceDetectionExampleScreenState extends State<FaceDetectionExampleScreen> {
  late final FaceDetectionNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = FaceDetectionNotifier();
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
          'XCamera Face Detection',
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
              'LIVE DETECT',
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<FaceDetectionState>(
        valueListenable: _notifier,
        builder: (BuildContext context, FaceDetectionState state, Widget? child) {
          return Column(
            children: [
              Expanded(
                child: Container(
                  color: Colors.black,
                  child: (() {
                    if (state.isInitialized && state.controller != null) {
                      return Center(
                        child: AspectRatio(
                          aspectRatio: 640 / 480,
                          child: CameraPreview(
                            state.controller!,
                            child: SizedBox.expand(
                              child: CustomPaint(
                                painter: FaceOverlayPainter(
                                  faces: state.detectedFaces,
                                  previewWidth: 640.0,
                                  previewHeight: 480.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    } else {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 16.0,
                          children: [
                            const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7C9E8A)),
                            ),
                            Text(
                              state.statusMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF7C9E8A),
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  })(),
                ),
              ),
              TelemetryPanel(state),
            ],
          );
        },
      ),
    );
  }
}
