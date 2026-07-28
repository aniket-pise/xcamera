// example/lib/face_detection/models/face_detection_state.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

/// Represents a face detected by Qualcomm Lightweight-Face-Detection model.
///
/// This model is designed for lightweight, real-time face detection on
/// mobile and embedded devices. It detects faces and provides bounding
/// boxes, confidence scores, and 5 facial landmarks.
///
/// The 5 landmarks correspond to:
/// 1. Right eye
/// 2. Left eye
/// 3. Nose
/// 4. Right mouth corner
/// 5. Left mouth corner
///
/// These landmarks are useful for face alignment, expression analysis,
/// and other face-related computer vision tasks.
class DetectedFace {
  /// Bounding box of the detected face in normalized coordinates (0.0 to 1.0).
  ///
  /// The bounding box represents the region of the image containing the face.
  /// Values are normalized relative to the image dimensions.
  final Rect boundingBox;

  /// Confidence score of the detection (0.0 to 1.0).
  ///
  /// Higher values indicate higher confidence that the detection is correct.
  /// Typically, values above 0.5 are considered valid detections.
  final double confidence;

  /// Facial landmarks as a list of 5 points in normalized coordinates.
  ///
  /// The landmarks are ordered as:
  /// - Index 0: Right eye
  /// - Index 1: Left eye
  /// - Index 2: Nose
  /// - Index 3: Right mouth corner
  /// - Index 4: Left mouth corner
  ///
  /// Values are normalized relative to the image dimensions.
  final List<Offset> landmarks;

  /// Creates a [DetectedFace] instance.
  ///
  /// Parameters:
  /// - [boundingBox]: The bounding box of the detected face.
  /// - [confidence]: The confidence score of the detection.
  /// - [landmarks]: The 5 facial landmarks.
  const DetectedFace({
    required this.boundingBox,
    required this.confidence,
    required this.landmarks,
  });
}

/// Immutable state for face detection feature.
///
/// This state class encapsulates all the runtime state of the face
/// detection feature, including initialization status, camera controller,
/// detected faces, and performance metrics.
///
/// It is designed to be immutable to facilitate predictable state
/// management in a declarative UI framework like Flutter.
class FaceDetectionState {
  /// Whether the face detection system has been initialized.
  ///
  /// This flag indicates if the camera and face detection model have
  /// been successfully initialized and are ready for inference.
  final bool isInitialized;

  /// A human-readable status message for the user interface.
  ///
  /// Used to display loading states, errors, or other status information
  /// to the user.
  final String statusMessage;

  /// The camera controller managing the video stream.
  ///
  /// This is used to access the camera stream for face detection
  /// inference and to control the camera preview.
  final CameraController? controller;

  /// List of faces detected in the current frame.
  ///
  /// This list is updated on each frame and contains all faces detected
  /// by the model in the current video frame.
  final List<DetectedFace> detectedFaces;

  /// The number of frames processed since face detection started.
  ///
  /// This counter is incremented on each frame and can be used for
  /// performance tracking and frame counting.
  final int frameCount;

  /// The inference time of the last frame in milliseconds.
  ///
  /// This value represents the time taken by the model to perform
  /// inference on the last processed frame. Useful for performance
  /// monitoring and optimization.
  final double lastInferenceMs;

  /// The average frames per second (FPS) of the face detection pipeline.
  ///
  /// This value represents the throughput of the face detection system,
  /// including frame capture, preprocessing, and inference.
  final double fps;

  /// Creates a [FaceDetectionState] instance with default or provided values.
  ///
  /// Parameters:
  /// - [isInitialized]: Whether the system is initialized (default: false).
  /// - [statusMessage]: Status message (default: 'Initializing...').
  /// - [controller]: Camera controller (default: null).
  /// - [detectedFaces]: List of detected faces (default: empty list).
  /// - [frameCount]: Number of processed frames (default: 0).
  /// - [lastInferenceMs]: Last inference time in ms (default: 0.0).
  /// - [fps]: Average frames per second (default: 0.0).
  const FaceDetectionState({
    this.isInitialized = false,
    this.statusMessage = 'Initializing...',
    this.controller,
    this.detectedFaces = const [],
    this.frameCount = 0,
    this.lastInferenceMs = 0.0,
    this.fps = 0.0,
  });

  /// Creates a copy of this [FaceDetectionState] with the given fields
  /// replaced with new values.
  ///
  /// This method provides a convenient way to update specific fields
  /// of the immutable state while preserving the others.
  ///
  /// Parameters:
  /// - [isInitialized]: New initialization state.
  /// - [statusMessage]: New status message.
  /// - [controller]: New camera controller.
  /// - [detectedFaces]: New list of detected faces.
  /// - [frameCount]: New frame count.
  /// - [lastInferenceMs]: New inference time.
  /// - [fps]: New frames per second.
  ///
  /// Returns a new [FaceDetectionState] instance with the specified fields
  /// replaced by the new values. Fields that are not specified retain
  /// their current values.
  FaceDetectionState copyWith({
    bool? isInitialized,
    String? statusMessage,
    CameraController? controller,
    List<DetectedFace>? detectedFaces,
    int? frameCount,
    double? lastInferenceMs,
    double? fps,
  }) {
    return FaceDetectionState(
      isInitialized: isInitialized ?? this.isInitialized,
      statusMessage: statusMessage ?? this.statusMessage,
      controller: controller ?? this.controller,
      detectedFaces: detectedFaces ?? this.detectedFaces,
      frameCount: frameCount ?? this.frameCount,
      lastInferenceMs: lastInferenceMs ?? this.lastInferenceMs,
      fps: fps ?? this.fps,
    );
  }
}
