// example/lib/media_capture/models/media_capture_state.dart

import 'package:xcamera/xcamera.dart';

/// Immutable state for media capture (picture & video recording) feature.
///
/// This state class encapsulates all the runtime state of the media capture
/// feature, including camera initialization, device selection, capture results,
/// and recording status.
///
/// The state is designed to be immutable to facilitate predictable state
/// management in a declarative UI framework like Flutter. Use [copyWith] to
/// create updated instances with specific fields changed.
///
/// Key features tracked:
/// - Camera discovery and selection
/// - Picture capture and results
/// - Video recording with pause/resume support
/// - Recording duration tracking
class MediaCaptureState {
  /// Whether the camera system has been initialized.
  ///
  /// This flag indicates if the camera controller has been successfully
  /// initialized and is ready for capture operations.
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
  /// capture operations. It is null until initialization completes.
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

  /// Last captured picture file.
  ///
  /// This holds the [XFile] reference to the most recently captured
  /// photo. It is null if no photo has been captured yet.
  final XFile? capturedPicture;

  /// Last recorded video file.
  ///
  /// This holds the [XFile] reference to the most recently recorded
  /// video. It is null if no video has been recorded yet.
  final XFile? recordedVideo;

  /// Whether video recording is in progress.
  ///
  /// This flag indicates if a video recording session is currently
  /// active and capturing video.
  final bool isRecordingVideo;

  /// Whether video recording is currently paused.
  ///
  /// This flag indicates if the active recording has been paused.
  /// Recording can be resumed with [CameraController.resumeRecording].
  final bool isRecordingPaused;

  /// Duration of the active recording in seconds.
  ///
  /// This value tracks the elapsed time of the current recording
  /// session, updated periodically during recording.
  final int recordingDurationSeconds;

  /// Creates a [MediaCaptureState] instance with default or provided values.
  ///
  /// Parameters:
  /// - [isInitialized]: Whether the system is initialized (default: false).
  /// - [isSwitching]: Whether camera switching is in progress (default: false).
  /// - [statusMessage]: Status message (default: 'Initializing...').
  /// - [controller]: Camera controller (default: null).
  /// - [availableCameras]: List of available cameras (default: empty).
  /// - [selectedCamera]: Selected camera (default: null).
  /// - [capturedPicture]: Captured picture file (default: null).
  /// - [recordedVideo]: Recorded video file (default: null).
  /// - [isRecordingVideo]: Recording state (default: false).
  /// - [isRecordingPaused]: Recording paused state (default: false).
  /// - [recordingDurationSeconds]: Recording duration (default: 0).
  const MediaCaptureState({
    this.isInitialized = false,
    this.isSwitching = false,
    this.statusMessage = 'Initializing...',
    this.controller,
    this.availableCameras = const [],
    this.selectedCamera,
    this.capturedPicture,
    this.recordedVideo,
    this.isRecordingVideo = false,
    this.isRecordingPaused = false,
    this.recordingDurationSeconds = 0,
  });

  /// Creates a copy of this [MediaCaptureState] with specific fields replaced.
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
  /// - [capturedPicture]: New captured picture file.
  /// - [recordedVideo]: New recorded video file.
  /// - [isRecordingVideo]: New recording state.
  /// - [isRecordingPaused]: New recording paused state.
  /// - [recordingDurationSeconds]: New recording duration.
  ///
  /// Returns a new [MediaCaptureState] instance with the specified fields
  /// replaced by the new values. Fields that are not specified retain
  /// their current values.
  MediaCaptureState copyWith({
    bool? isInitialized,
    bool? isSwitching,
    String? statusMessage,
    CameraController? controller,
    List<CameraDescription>? availableCameras,
    CameraDescription? selectedCamera,
    XFile? capturedPicture,
    XFile? recordedVideo,
    bool? isRecordingVideo,
    bool? isRecordingPaused,
    int? recordingDurationSeconds,
  }) {
    return MediaCaptureState(
      isInitialized: isInitialized ?? this.isInitialized,
      isSwitching: isSwitching ?? this.isSwitching,
      statusMessage: statusMessage ?? this.statusMessage,
      controller: controller ?? this.controller,
      availableCameras: availableCameras ?? this.availableCameras,
      selectedCamera: selectedCamera ?? this.selectedCamera,
      capturedPicture: capturedPicture ?? this.capturedPicture,
      recordedVideo: recordedVideo ?? this.recordedVideo,
      isRecordingVideo: isRecordingVideo ?? this.isRecordingVideo,
      isRecordingPaused: isRecordingPaused ?? this.isRecordingPaused,
      recordingDurationSeconds: recordingDurationSeconds ?? this.recordingDurationSeconds,
    );
  }
}
