// File Path: xcamera/lib/src/implementation/settings/stream/widgets/camera_preview.dart

part of '../stream.dart';

/// A widget that displays a live camera preview stream managed by a [CameraController].
///
/// This widget listens to image frames produced by the controller and renders
/// them on screen using a [RawImage] widget. Optionally, it can display a
/// custom overlay or child widget on top of the live camera feed.
class CameraPreview extends StatefulWidget {
  /// The controller that manages the camera stream and provides preview frames.
  final CameraController _controller;

  /// Optional widget to overlay on top of the live camera preview.
  ///
  /// This can be used to render UI elements such as focus indicators,
  /// capture buttons, or other decorations above the video stream.
  final Widget? child;

  /// Defines how the camera preview image should be inscribed into the available space.
  ///
  /// Defaults to [BoxFit.contain], which scales the preview uniformly so that it fits
  /// entirely within its parent, preserving the aspect ratio of the camera feed.
  final BoxFit fit;

  /// Creates a new [CameraPreview] widget that displays the live stream
  /// from the specified [controller].
  ///
  /// The [controller] must be an initialized instance of [CameraController]
  /// that manages a valid camera device and stream. This widget automatically
  /// starts the camera preview and updates as new frames are received.
  ///
  /// The optional [child] widget can be provided to overlay custom UI
  /// elements (for example, focus indicators, capture buttons, or filters)
  /// on top of the live camera feed.
  ///
  /// The [fit] parameter controls how the preview image is scaled and
  /// positioned within its container.
  ///
  /// Parameters:
  /// - [controller] → The [CameraController] responsible for camera operations.
  /// - [child] → An optional widget to render above the camera preview.
  /// - [fit] → Defines how the preview is sized within its parent. Defaults to [BoxFit.contain].
  const CameraPreview(
    CameraController controller, {
    super.key,
    this.child,
    this.fit = BoxFit.contain,
  }) : _controller = controller;

  @override
  State<CameraPreview> createState() => _CameraPreviewState();
}

/// Internal state class for [CameraPreview].
///
/// This state is responsible for starting the camera stream and preview loop
/// when the widget is first initialized, and rebuilding the UI when new
/// frames become available.
class _CameraPreviewState extends State<CameraPreview> {
  @override
  void initState() {
    super.initState();

    // Initialize the camera stream and preview loop asynchronously.
    _init();
  }

  /// Initializes the camera stream and starts the preview loop.
  ///
  /// Throws a [StreamControlException] if the camera stream is not yet initialized.
  ///
  /// Function-level explanation:
  /// 1. Checks whether the controller is initialized; if not, throws an exception.
  /// 2. If the preview is not paused, starts the camera stream and preview loop asynchronously.
  /// 3. Handles any exceptions and rethrows them for upstream handling.
  Future<void> _init() async {
    try {
      // Verify that the camera controller has been initialized before starting the stream.
      if (!widget._controller._isInitialized.value) {
        throw StreamInitializationException(
          message: 'Camera controller must be initialized before starting preview.',
        );
      }

      // Only start the camera stream if the streaming is not paused.
      if (!widget._controller._isStreaming.value) {
        // Start the camera stream to begin capturing frames.
        await widget._controller._startStream();

        // Begin the stream rendering loop to continuously update the displayed frames.
        await widget._controller._startStreamLoop();
      }
    } catch (exception) {
      // Rethrow any exceptions to allow the caller to handle initialization errors.
      rethrow;
    }
  }

  /// Cleans up resources used by the camera controller.
  ///
  /// Function-level explanation:
  /// 1. Calls the controller's dispose method to release native camera resources.
  /// 2. Ensures that all camera streams and stream loops are stopped gracefully.
  Future<void> _dispose() async => await widget._controller.dispose();

  @override
  void dispose() {
    // Dispose of camera resources asynchronously.
    _dispose();

    // Call the superclass dispose to complete the widget disposal lifecycle.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF000000),
      child: Stack(
        children: [
          /// The main live camera preview area.
          ///
          /// Uses [StreamBuilder] to rebuild the UI whenever
          /// a new image frame is emitted from the controller's image stream.
          StreamBuilder<Image>(
            stream: widget._controller._imageStreamController?.stream,
            builder: (BuildContext context, AsyncSnapshot<Image> snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return Positioned.fill(
                  child: RawImage(
                    image: snapshot.data!,
                    fit: widget.fit,
                  ),
                );
              } else {
                // No frame available yet → render nothing.
                return const SizedBox.shrink();
              }
            },
          ),

          /// Optional overlay widget rendered on top of the live preview.
          ///
          /// This can include custom UI elements such as focus indicators,
          /// grid lines, capture controls, or any other widgets.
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
