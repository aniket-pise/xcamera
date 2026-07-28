// example/lib/media_capture/notifiers/media_capture_notifier.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/media_capture_state.dart';

/// StateNotifier managing camera lifecycle, photo taking, video recording,
/// and camera switching.
///
/// This notifier orchestrates all media capture operations:
/// - Camera discovery and selection
/// - Camera initialization and switching
/// - Photo capture
/// - Video recording with pause/resume support
/// - Recording duration tracking
///
/// The notifier maintains the current [MediaCaptureState] and provides
/// methods to perform capture operations. All state updates are propagated
/// through the [ValueNotifier] interface for reactive UI updates.
class MediaCaptureNotifier extends ValueNotifier<MediaCaptureState> {
  Timer? _recordingTimer;

  /// Creates a [MediaCaptureNotifier] and discovers available camera hardware.
  MediaCaptureNotifier() : super(const MediaCaptureState()) {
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
    } catch (e) {
      // Handle any initialization errors.
      value = value.copyWith(
        statusMessage: 'Failed to initialize camera: $e',
        isSwitching: false,
        isInitialized: false,
      );
    }
  }

  /// Captures a photo snapshot.
  ///
  /// This method captures the current frame from the camera stream
  /// and saves it as a PNG image.
  ///
  /// Returns the captured [XFile] on success, or null if capture fails.
  Future<XFile?> takePicture() async {
    // Verify the camera is initialized before capturing.
    if (value.controller == null || !value.isInitialized) return null;

    try {
      // Update state to indicate photo capture in progress.
      value = value.copyWith(statusMessage: 'Capturing photo...');

      // Execute the photo capture.
      final XFile photo = await value.controller!.takePicture();

      // Update state with the captured photo.
      value = value.copyWith(
        capturedPicture: photo,
        statusMessage: 'Photo captured successfully',
      );
      return photo;
    } catch (e) {
      // Handle any capture errors.
      value = value.copyWith(statusMessage: 'Photo capture failed: $e');
      return null;
    }
  }

  /// Starts H.264 video recording.
  ///
  /// This method begins encoding and saving the video stream to a file.
  ///
  /// Parameters:
  /// - [enableAudio]: Whether to capture audio (default: true).
  Future<void> startVideoRecording({bool enableAudio = true}) async {
    // Verify the camera is initialized and not already recording.
    if (value.controller == null || !value.isInitialized || value.isRecordingVideo) return;

    try {
      // Update state to indicate recording start.
      value = value.copyWith(statusMessage: 'Starting video recording...');

      // Start the video recording with audio setting.
      await value.controller!.startVideoRecording(enableAudio: enableAudio);

      // Start a timer to track recording duration.
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        // Only increment duration if recording is active and not paused.
        if (value.isRecordingVideo && !value.isRecordingPaused) {
          value = value.copyWith(
            recordingDurationSeconds: value.recordingDurationSeconds + 1,
          );
        }
      });

      // Update state to reflect recording state.
      value = value.copyWith(
        isRecordingVideo: true,
        isRecordingPaused: false,
        recordingDurationSeconds: 0,
        statusMessage: 'Recording video...',
      );
    } catch (e) {
      // Handle any recording start errors.
      value = value.copyWith(statusMessage: 'Start recording failed: $e');
    }
  }

  /// Pauses an active video recording session.
  ///
  /// This method temporarily suspends the video recording without
  /// finalizing the output file.
  Future<void> pauseVideoRecording() async {
    // Verify there is an active recording that can be paused.
    if (value.controller == null || !value.isRecordingVideo || value.isRecordingPaused) return;

    try {
      // Pause the video recording.
      await value.controller!.pauseVideoRecording();

      // Update state to reflect paused state.
      value = value.copyWith(
        isRecordingPaused: true,
        statusMessage: 'Video recording paused',
      );
    } catch (e) {
      // Handle any pause errors.
      value = value.copyWith(statusMessage: 'Pause recording failed: $e');
    }
  }

  /// Resumes a paused video recording session.
  ///
  /// This method resumes a previously paused video recording session.
  Future<void> resumeVideoRecording() async {
    // Verify there is a paused recording to resume.
    if (value.controller == null || !value.isRecordingVideo || !value.isRecordingPaused) return;

    try {
      // Resume the video recording.
      await value.controller!.resumeVideoRecording();

      // Update state to reflect resumed state.
      value = value.copyWith(
        isRecordingPaused: false,
        statusMessage: 'Resumed video recording',
      );
    } catch (e) {
      // Handle any resume errors.
      value = value.copyWith(statusMessage: 'Resume recording failed: $e');
    }
  }

  /// Stops video recording and returns the recorded file.
  ///
  /// This method finalizes the video recording, closes the output file,
  /// and returns the file path as an [XFile] object.
  ///
  /// Returns the recorded [XFile] on success, or null if recording fails.
  Future<XFile?> stopVideoRecording() async {
    // Verify there is an active recording to stop.
    if (value.controller == null || !value.isRecordingVideo) return null;

    try {
      // Update state to indicate recording finalization.
      value = value.copyWith(statusMessage: 'Finalizing video recording...');

      // Stop the video recording and get the file path.
      final XFile video = await value.controller!.stopVideoRecording();

      // Cancel the duration timer.
      _recordingTimer?.cancel();
      _recordingTimer = null;

      // Update state to reflect stopped state.
      value = value.copyWith(
        isRecordingVideo: false,
        isRecordingPaused: false,
        recordedVideo: video,
        statusMessage: 'Video saved successfully',
      );
      return video;
    } catch (e) {
      // Cancel the duration timer on error.
      _recordingTimer?.cancel();
      _recordingTimer = null;

      // Update state to reflect error state.
      value = value.copyWith(
        isRecordingVideo: false,
        isRecordingPaused: false,
        statusMessage: 'Stop recording failed: $e',
      );
      return null;
    }
  }

  @override
  void dispose() {
    // Clean up resources.
    _recordingTimer?.cancel();

    value.controller?.dispose();

    super.dispose();
  }
}
