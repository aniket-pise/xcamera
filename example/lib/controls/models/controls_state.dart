// example/lib/controls/models/controls_state.dart

import 'package:xcamera/xcamera.dart';

/// Immutable state for the camera controls feature.
///
/// This state class encapsulates all the runtime state of the controls
/// example, including camera initialization, device selection, and the
/// list of V4L2 hardware controls discovered on the active device.
///
/// The state is designed to be immutable to facilitate predictable state
/// management in a declarative UI framework like Flutter. Use [copyWith] to
/// create updated instances with specific fields changed.
///
/// Key features tracked:
/// - Camera discovery and selection
/// - V4L2 control enumeration and current values
/// - Loading state for asynchronous control operations
class ControlsState {
  /// Whether the camera system has been initialized.
  ///
  /// This flag indicates if the camera controller has been successfully
  /// initialized and is ready for control operations.
  final bool isInitialized;

  /// Whether a camera switch operation is currently in progress.
  ///
  /// This flag prevents concurrent switch operations and provides
  /// visual feedback to the user during camera switching.
  final bool isSwitching;

  /// Human-readable status or error message.
  ///
  /// Used to display loading states, errors, or status information
  /// to the user in the UI.
  final String statusMessage;

  /// Active camera controller.
  ///
  /// This controller manages the camera lifecycle, preview, and
  /// control operations. It is null until initialization completes.
  final CameraController? controller;

  /// List of discovered camera descriptions.
  ///
  /// This list contains all camera devices available on the system,
  /// populated during the discovery phase.
  final List<CameraDescription> availableCameras;

  /// Currently selected camera description.
  ///
  /// This identifies which camera is currently active and being
  /// controlled by the camera controller.
  final CameraDescription? selectedCamera;

  /// List of V4L2 hardware controls available on the active camera.
  ///
  /// This list is populated by querying the camera device for all
  /// supported controls (brightness, contrast, exposure, etc.) and
  /// is refreshed when controls are modified or the camera is switched.
  final List<V4L2Control> controls;

  /// Whether a control query or set operation is in progress.
  ///
  /// This flag provides visual feedback while the system is loading
  /// controls from the device or applying a control value change.
  final bool isLoadingControls;

  /// Creates a [ControlsState] instance with default or provided values.
  ///
  /// Parameters:
  /// - [isInitialized]: Whether the system is initialized (default: false).
  /// - [isSwitching]: Whether camera switching is in progress (default: false).
  /// - [statusMessage]: Status message (default: 'Initializing...').
  /// - [controller]: Camera controller (default: null).
  /// - [availableCameras]: List of available cameras (default: empty).
  /// - [selectedCamera]: Selected camera (default: null).
  /// - [controls]: List of V4L2 controls (default: empty).
  /// - [isLoadingControls]: Whether controls are loading (default: false).
  const ControlsState({
    this.isInitialized = false,
    this.isSwitching = false,
    this.statusMessage = 'Initializing...',
    this.controller,
    this.availableCameras = const [],
    this.selectedCamera,
    this.controls = const [],
    this.isLoadingControls = false,
  });

  /// Creates a copy of this [ControlsState] with specific fields replaced.
  ///
  /// This method provides a convenient way to update specific fields
  /// of the immutable state while preserving the others.
  ///
  /// Parameters:
  /// - [isInitialized]: New initialization state.
  /// - [isSwitching]: New camera switching state.
  /// - [statusMessage]: New status message.
  /// - [controller]: New camera controller.
  /// - [availableCameras]: New list of available cameras.
  /// - [selectedCamera]: New selected camera.
  /// - [controls]: New list of V4L2 controls.
  /// - [isLoadingControls]: New loading controls state.
  ///
  /// Returns a new [ControlsState] instance with the specified fields
  /// replaced by the new values. Fields that are not specified retain
  /// their current values.
  ControlsState copyWith({
    bool? isInitialized,
    bool? isSwitching,
    String? statusMessage,
    CameraController? controller,
    List<CameraDescription>? availableCameras,
    CameraDescription? selectedCamera,
    List<V4L2Control>? controls,
    bool? isLoadingControls,
  }) {
    return ControlsState(
      isInitialized: isInitialized ?? this.isInitialized,
      isSwitching: isSwitching ?? this.isSwitching,
      statusMessage: statusMessage ?? this.statusMessage,
      controller: controller ?? this.controller,
      availableCameras: availableCameras ?? this.availableCameras,
      selectedCamera: selectedCamera ?? this.selectedCamera,
      controls: controls ?? this.controls,
      isLoadingControls: isLoadingControls ?? this.isLoadingControls,
    );
  }
}
