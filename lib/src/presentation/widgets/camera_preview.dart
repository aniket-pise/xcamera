// lib/src/presentation/widgets/camera_preview.dart

import 'package:flutter/material.dart';

import '../../core/errors/camera_exception.dart';
import '../controller/camera_controller.dart';

/// A widget that displays a live camera preview stream managed by a
/// [CameraController].
///
/// The [CameraPreview] widget renders the camera's video stream using a
/// hardware-accelerated texture. It manages the streaming lifecycle by
/// automatically starting the stream when the widget is mounted and
/// ensuring the controller is properly initialized before rendering.
///
/// This widget provides a flexible preview surface that can be customized
/// with different [BoxFit] options and overlay widgets.
class CameraPreview extends StatefulWidget {
  /// The controller managing the camera lifecycle and native texture.
  ///
  /// The controller must be initialized before creating this widget.
  /// If the controller is not initialized, a [CameraUnknownException]
  /// will be thrown during initialization.
  final CameraController _controller;

  /// An optional child widget to overlay on top of the camera preview.
  ///
  /// This can be used to add UI elements such as focus indicators,
  /// camera controls, or informational overlays on top of the video
  /// stream. The child is positioned to fill the entire preview area.
  final Widget? child;

  /// The formatting box fit algorithm for the camera preview.
  ///
  /// Determines how the camera feed is scaled and positioned within the
  /// widget's constraints. Defaults to [BoxFit.contain] to preserve the
  /// aspect ratio while fitting within the available space.
  ///
  /// Common values include [BoxFit.contain], [BoxFit.cover], and
  /// [BoxFit.fill].
  final BoxFit fit;

  /// Creates a [CameraPreview] widget.
  ///
  /// The [controller] parameter is required and must be a fully
  /// initialized [CameraController] instance. The [fit] parameter
  /// defaults to [BoxFit.contain] if not specified.
  const CameraPreview(
    this._controller, {
    super.key,
    this.child,
    this.fit = BoxFit.contain,
  });

  @override
  State<CameraPreview> createState() => _CameraPreviewState();
}

/// State for the [CameraPreview] widget.
///
/// Manages the initialization and lifecycle of the camera stream,
/// ensuring the preview is properly set up when the widget is mounted
/// and cleaned up when the widget is disposed.
class _CameraPreviewState extends State<CameraPreview> {
  @override
  void initState() {
    super.initState();

    // Verify that the camera controller has been properly initialized.
    if (!widget._controller.isInitialized) {
      throw CameraUnknownException(
        'Camera controller must be initialized before rendering CameraPreview.',
      );
    }

    // Initialize the camera stream when the widget is mounted.
    _initStream();
  }

  /// Initializes the camera stream for the preview.
  ///
  /// This method starts the video stream if it hasn't been started already.
  /// After successful initialization, it triggers a rebuild to reflect
  /// the streaming state.
  ///
  /// Throws a [CameraUnknownException] if the stream fails to start.
  Future<void> _initStream() async {
    try {
      // Start the streaming session if it hasn't been started yet.
      if (!widget._controller.isStreaming) {
        await widget._controller.startStream();
      }

      // Trigger a rebuild to update the UI with the streaming state.
      if (mounted) setState(() {});
    } catch (e) {
      // Re-throw the exception to be handled by the calling context.
      rethrow;
    }
  }

  @override
  void dispose() {
    // Stop the camera stream when the widget is being removed from the tree.
    if (widget._controller.isStreaming) {
      widget._controller.stopStream();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget._controller.isInitialized) {
      return ColoredBox(
        color: const Color(0xFF000000),
        child: Stack(
          children: [
            Positioned.fill(
              child: FittedBox(
                fit: widget.fit,
                child: SizedBox(
                  width: widget._controller.resolution!.width,
                  height: widget._controller.resolution!.height,
                  child: Texture(
                    textureId: widget._controller.textureId!,
                  ),
                ),
              ),
            ),
            if (widget.child != null) ...[
              Positioned.fill(
                child: widget.child!,
              ),
            ],
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
