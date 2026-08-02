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

  /// A builder that displays a placeholder widget while the camera is
  /// initializing or loading.
  ///
  /// This builder is called when the camera stream is not yet available
  /// (e.g., during initialization or when no texture is available).
  /// The [context] parameter provides the build context.
  ///
  /// If not provided, a default loading indicator will be shown.
  final Widget Function(BuildContext context)? placeholderBuilder;

  /// A builder that displays an error widget when the camera preview fails.
  ///
  /// This builder is called when an error occurs during camera initialization
  /// or streaming. The [context] parameter provides the build context, and
  /// [error] contains the exception that occurred.
  ///
  /// If not provided, a default error message will be shown.
  final Widget Function(BuildContext context, dynamic error)? errorBuilder;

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
    this.placeholderBuilder,
    this.errorBuilder,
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
  /// Indicates whether an error has occurred.
  bool _hasError = false;

  /// The error object if an error has occurred.
  dynamic _error;

  /// Indicates whether the stream is currently initializing.
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // Verify that the camera controller has been properly initialized.
    if (!widget._controller.isInitialized) {
      _setError(
        CameraUnknownException(
          'Camera controller must be initialized before rendering CameraPreview.',
        ),
      );
    } else {
      // Initialize the camera stream when the widget is mounted.
      _initStream();
    }
  }

  /// Sets the error state and triggers a rebuild.
  void _setError(dynamic error) {
    setState(() {
      _hasError = true;
      _error = error;
      _isLoading = false;
    });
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

      // Update the loading state and trigger a rebuild.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      // Set the error state to display the error UI.
      if (mounted) {
        _setError(e);
      }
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
    if (_hasError) {
      if (widget.errorBuilder != null) {
        return widget.errorBuilder!(context, _error);
      } else {
        return Container(
          color: Colors.black,
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16.0,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 16.0,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 36,
                    ),
                    Text(
                      'Camera Error',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 18.0,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _error?.toString() ?? 'An unknown error occurred',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                      fontSize: 14.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } else if (_isLoading || !widget._controller.isStreaming) {
      if (widget.placeholderBuilder != null) {
        return widget.placeholderBuilder!(context);
      } else {
        return Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 24.0,
              children: [
                const SizedBox(
                  width: 36.0,
                  height: 36.0,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                ),
                Text(
                  'Loading camera...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    fontSize: 16.0,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } else {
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
    }
  }
}
