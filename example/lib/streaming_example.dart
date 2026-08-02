// example/lib/streaming_example.dart

import 'package:flutter/material.dart';

import 'streaming/models/streaming_state.dart';
import 'streaming/notifiers/streaming_notifier.dart';
import 'streaming/widgets/camera_preview_card.dart';
import 'streaming/widgets/device_selector_card.dart';
import 'streaming/widgets/ip_camera_preview_card.dart';
import 'streaming/widgets/ip_connection_card.dart';
import 'streaming/widgets/server_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StreamingApp());
}

class StreamingApp extends StatelessWidget {
  const StreamingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XCamera Streaming & IP Cam',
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
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
          ),
        ),
      ),
      home: const StreamingExampleScreen(),
    );
  }
}

class StreamingExampleScreen extends StatefulWidget {
  const StreamingExampleScreen({super.key});

  @override
  State<StreamingExampleScreen> createState() => _StreamingExampleScreenState();
}

class _StreamingExampleScreenState extends State<StreamingExampleScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final StreamingNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _notifier = StreamingNotifier();
  }

  @override
  void dispose() {
    _notifier.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'XCamera Streaming & Client',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 16.0,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF7C9E8A),
          labelColor: const Color(0xFF7C9E8A),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(
              icon: Icon(Icons.settings_input_antenna),
              text: 'Local Stream Server',
            ),
            Tab(
              icon: Icon(Icons.settings_ethernet),
              text: 'IP Camera Client',
            ),
          ],
        ),
      ),
      body: ValueListenableBuilder<StreamingState>(
        valueListenable: _notifier,
        builder: (BuildContext context, StreamingState state, Widget? child) {
          return TabBarView(
            controller: _tabController,
            children: [
              if (state.localError.isNotEmpty) ...[
                Center(
                  child: Text(
                    state.localError,
                    style: const TextStyle(
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ] else if (state.localCameras.isEmpty) ...[
                const Center(child: CircularProgressIndicator()),
              ] else ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 900) {
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16.0,
                          children: [
                            Expanded(
                              flex: 3,
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  spacing: 16.0,
                                  children: [
                                    DeviceSelectorCard(state: state, notifier: _notifier),
                                    CameraPreviewCard(state),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  spacing: 16.0,
                                  children: [
                                    ServerCard(
                                      title: 'RTSP Stream Server Output',
                                      isRunning: state.isRtspServerRunning,
                                      urlPrefix: 'rtsp://',
                                      defaultPort: '8554',
                                      defaultPath: '/live',
                                      localIp: state.localIp,
                                      isLocalInitialized: state.isLocalInitialized,
                                      onToggle: _notifier.toggleRtspServer,
                                    ),
                                    ServerCard(
                                      title: 'HTTP MJPEG Server Output',
                                      isRunning: state.isHttpServerRunning,
                                      urlPrefix: 'http://',
                                      defaultPort: '8080',
                                      defaultPath: '/stream',
                                      localIp: state.localIp,
                                      isLocalInitialized: state.isLocalInitialized,
                                      onToggle: _notifier.toggleHttpServer,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16.0,
                          children: [
                            DeviceSelectorCard(state: state, notifier: _notifier),
                            CameraPreviewCard(state),
                            ServerCard(
                              title: 'RTSP Stream Server Output',
                              isRunning: state.isRtspServerRunning,
                              urlPrefix: 'rtsp://',
                              defaultPort: '8554',
                              defaultPath: '/live',
                              localIp: state.localIp,
                              isLocalInitialized: state.isLocalInitialized,
                              onToggle: _notifier.toggleRtspServer,
                            ),
                            ServerCard(
                              title: 'HTTP MJPEG Server Output',
                              isRunning: state.isHttpServerRunning,
                              urlPrefix: 'http://',
                              defaultPort: '8080',
                              defaultPath: '/stream',
                              localIp: state.localIp,
                              isLocalInitialized: state.isLocalInitialized,
                              onToggle: _notifier.toggleHttpServer,
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ],
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  if (constraints.maxWidth > 900) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 16.0,
                        children: [
                          Expanded(
                            flex: 3,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 16.0,
                                children: [
                                  if (state.ipError.isNotEmpty) ...[
                                    Text(
                                      state.ipError,
                                      style: const TextStyle(color: Colors.redAccent),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                  IpCameraPreviewCard(state),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: SingleChildScrollView(
                              child: IpConnectionCard(state: state, notifier: _notifier),
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16.0,
                        children: [
                          IpConnectionCard(state: state, notifier: _notifier),
                          if (state.ipError.isNotEmpty) ...[
                            Text(
                              state.ipError,
                              style: const TextStyle(color: Colors.redAccent),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          IpCameraPreviewCard(state),
                        ],
                      ),
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
