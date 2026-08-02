// example/lib/controls/notifiers/controls_notifier.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/controls_state.dart';

/// StateNotifier managing camera lifecycle and V4L2 hardware control operations.
///
/// This notifier orchestrates all camera control operations:
/// - Camera discovery and selection
/// - Camera initialization and switching
/// - Querying supported V4L2 controls
/// - Setting individual control values
/// - Resetting controls to their default values
///
/// The notifier maintains the current [ControlsState] and provides
/// methods to perform control operations. All state updates are propagated
/// through the [ValueNotifier] interface for reactive UI updates.
class ControlsNotifier extends ValueNotifier<ControlsState> {
  /// Creates a [ControlsNotifier] and discovers available camera hardware.
  ControlsNotifier() : super(const ControlsState()) {
    initCameras();
  }

  /// Discovers available cameras and initializes the first camera.
  ///
  /// This method:
  /// 1. Enumerates all available cameras on the system
  /// 2. Selects the first camera by default
  /// 3. Initializes the camera controller
  ///
  /// Updates the state with discovery progress and any errors encountered.
  Future<void> initCameras() async {
    try {
      // Step 1: Update state to indicate camera discovery in progress.
      value = value.copyWith(
        statusMessage: 'Discovering cameras...',
        isSwitching: true,
      );

      // Step 2: Enumerate all available cameras.
      final List<CameraDescription> cameras = await availableCameras();
      if (cameras.isEmpty) {
        // No cameras found - update state accordingly.
        value = value.copyWith(
          statusMessage: 'No cameras found on device.',
          isSwitching: false,
          isInitialized: false,
        );
        return;
      }

      // Step 3: Store the camera list and select the first camera.
      value = value.copyWith(
        availableCameras: cameras,
        selectedCamera: cameras.first,
      );

      // Step 4: Initialize the selected camera.
      await selectCamera(cameras.first);
    } catch (e) {
      // Handle any discovery errors.
      value = value.copyWith(
        statusMessage: 'Failed to discover cameras: $e',
        isSwitching: false,
        isInitialized: false,
      );
    }
  }

  /// Switches the active camera to the specified [camera].
  ///
  /// This method:
  /// 1. Disposes the existing camera controller if any
  /// 2. Creates and initializes a new controller for the selected camera
  /// 3. Starts the camera stream
  /// 4. Loads the V4L2 controls for the new camera
  ///
  /// Parameters:
  /// - [camera]: The camera description to switch to.
  Future<void> selectCamera(CameraDescription camera) async {
    // Update state to indicate camera switching in progress.
    value = value.copyWith(
      isSwitching: true,
      isInitialized: false,
      selectedCamera: camera,
      statusMessage: 'Initializing camera...',
      controls: [],
    );

    try {
      // Dispose the existing controller if one exists.
      if (value.controller != null) {
        await value.controller!.dispose();
      }

      // Create and initialize the new camera controller.
      final CameraController controller = CameraController(camera, ResolutionPreset.high);

      await controller.initialize();
      await controller.startStream();

      // Update state to reflect successful initialization.
      value = value.copyWith(
        controller: controller,
        isInitialized: true,
        isSwitching: false,
        statusMessage: 'Camera ready',
      );

      // Load V4L2 controls for the newly initialized camera.
      await loadControls();
    } catch (e) {
      // Handle any initialization errors.
      value = value.copyWith(
        statusMessage: 'Failed to initialize camera: $e',
        isSwitching: false,
        isInitialized: false,
      );
    }
  }

  /// Queries the active camera for all supported V4L2 hardware controls.
  ///
  /// This method calls [CameraController.getSupportedControls] and updates
  /// the state with the list of available controls. Each control includes
  /// its name, type, value range, step, default, and current value.
  Future<void> loadControls() async {
    // Verify the camera is initialized before querying controls.
    if (value.controller == null || !value.isInitialized) return;

    // Update state to indicate controls are loading.
    value = value.copyWith(isLoadingControls: true);

    try {
      // Query the device for all supported V4L2 controls.
      final List<V4L2Control> controls = await value.controller!.getSupportedControls();

      // Update state with the discovered controls.
      value = value.copyWith(
        controls: controls,
        isLoadingControls: false,
        statusMessage: '${controls.length} controls loaded',
      );
    } catch (e) {
      // Handle any control query errors.
      value = value.copyWith(
        isLoadingControls: false,
        statusMessage: 'Failed to load controls: $e',
      );
    }
  }

  /// Sets a V4L2 control value on the active camera.
  ///
  /// This method adjusts a hardware parameter by its control ID and then
  /// refreshes the full control list to reflect the updated current values.
  ///
  /// Parameters:
  /// - [controlId]: The V4L2 control identifier (e.g., V4L2_CID_BRIGHTNESS).
  /// - [controlValue]: The value to set for the control.
  Future<void> setControlValue(int controlId, int controlValue) async {
    // Verify the camera is initialized before setting a control.
    if (value.controller == null || !value.isInitialized) return;

    try {
      // Set the control value on the device.
      await value.controller!.setControl(
        controlId: controlId,
        value: controlValue,
      );

      // Refresh the full control list to reflect the updated values.
      await loadControls();
    } catch (e) {
      // Handle any control set errors.
      value = value.copyWith(
        statusMessage: 'Failed to set control: $e',
      );
    }
  }

  /// Resets a single V4L2 control to its factory default value.
  ///
  /// Parameters:
  /// - [control]: The V4L2 control to reset.
  Future<void> resetControl(V4L2Control control) async {
    await setControlValue(control.id, control.defaultValue);
  }

  /// Resets all V4L2 controls to their factory default values.
  ///
  /// This method iterates through all loaded controls and sets each
  /// one back to its default value. Only controls whose current value
  /// differs from the default are reset to minimize device calls.
  Future<void> resetAllControls() async {
    // Verify the camera is initialized before resetting controls.
    if (value.controller == null || !value.isInitialized) return;

    value = value.copyWith(isLoadingControls: true);

    try {
      // Reset each control that differs from its default value.
      for (final V4L2Control control in value.controls) {
        if (control.currentValue != control.defaultValue) {
          await value.controller!.setControl(
            controlId: control.id,
            value: control.defaultValue,
          );
        }
      }

      // Refresh the full control list to reflect the reset values.
      await loadControls();
    } catch (e) {
      // Handle any reset errors.
      value = value.copyWith(
        isLoadingControls: false,
        statusMessage: 'Failed to reset controls: $e',
      );
    }
  }

  @override
  void dispose() {
    // Clean up resources.
    value.controller?.dispose();

    super.dispose();
  }
}
