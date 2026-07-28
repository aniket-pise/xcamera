// example/lib/face_detection/notifiers/face_detection_notifier.dart

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:xcamera/xcamera.dart';

import '../models/face_detection_state.dart';

/// StateNotifier responsible for managing camera lifecycle, TFLite model execution,
/// frame preprocessing, and Qualcomm face detection postprocessing decoding.
///
/// This notifier orchestrates the entire face detection pipeline:
/// 1. Loading the Qualcomm Lightweight-Face-Detection TFLite model
/// 2. Initializing the camera and starting the video stream
/// 3. Processing each frame through the detection pipeline
/// 4. Postprocessing model outputs to extract faces with bounding boxes and landmarks
/// 5. Applying Non-Maximum Suppression (NMS) to remove duplicate detections
///
/// The pipeline is designed for real-time performance on mobile and embedded devices,
/// using a lightweight model that runs efficiently on CPU.
class FaceDetectionNotifier extends ValueNotifier<FaceDetectionState> {
  /// Creates a [FaceDetectionNotifier] and initializes the detection pipeline.
  FaceDetectionNotifier() : super(const FaceDetectionState()) {
    _initialize();
  }

  Interpreter? _interpreter;
  bool _isModelLoaded = false;
  bool _isProcessingFrame = false;

  int _fpsFrameCounter = 0;
  DateTime? _lastFpsCalcTime;

  // Model input/output dimensions.
  static const int _modelWidth = 640;
  static const int _modelHeight = 480;
  static const int _gridRows = 60;
  static const int _gridCols = 80;

  // Pre-allocated buffers for zero-allocation inference.
  late Uint8List _inputBuffer;
  late Uint8List _outputScoreBuffer;
  late Uint8List _outputBoxBuffer;
  late Uint8List _outputLandmarkBuffer;

  /// Initializes the face detection system.
  ///
  /// This method:
  /// 1. Loads the Qualcomm face detection TFLite model
  /// 2. Initializes input/output buffers
  /// 3. Discovers available cameras
  /// 4. Initializes and starts the camera controller
  /// 5. Starts streaming frames for detection
  Future<void> _initialize() async {
    try {
      // Step 1: Load the TFLite model from assets.
      value = value.copyWith(statusMessage: 'Loading Qualcomm Face Model...');
      _interpreter = await Interpreter.fromAsset('assets/face_detection.tflite');

      // Allocate buffers for model input and outputs.
      _inputBuffer = Uint8List(1 * _modelHeight * _modelWidth * 1);
      _outputScoreBuffer = Uint8List(1 * _gridRows * _gridCols * 1);
      _outputBoxBuffer = Uint8List(1 * _gridRows * _gridCols * 4);
      _outputLandmarkBuffer = Uint8List(1 * _gridRows * _gridCols * 10);

      _isModelLoaded = true;

      // Step 2: Discover available cameras.
      value = value.copyWith(statusMessage: 'Discovering cameras...');
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        value = value.copyWith(statusMessage: 'No cameras found on device.');
        return;
      }

      // Step 3: Initialize and start the camera controller.
      final camera = cameras.first;
      final controller = CameraController(
        camera,
        ResolutionPreset.medium, // Use medium resolution for balanced performance.
      );

      await controller.initialize();
      await controller.startStream();

      value = value.copyWith(
        isInitialized: true,
        controller: controller,
        statusMessage: 'Starting image stream...',
      );

      // Step 4: Start streaming frames to the detection callback.
      await controller.startImageStream(_onCameraFrame);
      value = value.copyWith(statusMessage: 'Face detection active');
    } catch (e) {
      // Handle any initialization errors.
      value = value.copyWith(statusMessage: 'Error: $e');
    }
  }

  /// Callback invoked for each camera frame.
  ///
  /// This method processes each frame through the detection pipeline:
  /// 1. Preprocesses the image to grayscale
  /// 2. Runs the TFLite model inference
  /// 3. Postprocesses outputs to extract faces
  /// 4. Updates the state with detected faces and performance metrics
  ///
  /// @param image The raw camera image received from the stream.
  void _onCameraFrame(CameraImage image) {
    // Skip processing if the model isn't loaded or another frame is being processed.
    if (!_isModelLoaded || _interpreter == null || _isProcessingFrame) return;

    _isProcessingFrame = true;
    final newFrameCount = value.frameCount + 1;

    // Calculate FPS for performance monitoring.
    final now = DateTime.now();
    _fpsFrameCounter++;
    double currentFps = value.fps;
    if (_lastFpsCalcTime == null) {
      _lastFpsCalcTime = now;
    } else {
      final diff = now.difference(_lastFpsCalcTime!).inMilliseconds;
      if (diff >= 1000) {
        currentFps = (_fpsFrameCounter * 1000.0) / diff;
        _fpsFrameCounter = 0;
        _lastFpsCalcTime = now;
      }
    }

    // Start timing the inference.
    final stopwatch = Stopwatch()..start();

    try {
      // Step 1: Preprocess the image to grayscale format.
      _preprocessImageToGrayscale(image);

      // Step 2: Run the TFLite model inference.
      final inputs = [_inputBuffer];
      final outputs = {
        0: _outputScoreBuffer, // Confidence scores.
        1: _outputBoxBuffer, // Bounding box coordinates.
        2: _outputLandmarkBuffer, // Facial landmarks.
      };

      _interpreter!.runForMultipleInputs(inputs, outputs);

      // Calculate inference time.
      stopwatch.stop();
      final inferenceMs = stopwatch.elapsedMicroseconds / 1000.0;

      // Step 3: Postprocess outputs to extract detected faces.
      final faces = _postprocessOutputs(
        scoreThreshold: 0.70,
        previewWidth: image.width.toDouble(),
        previewHeight: image.height.toDouble(),
      );

      // Step 4: Update the state with detection results.
      value = value.copyWith(
        detectedFaces: faces,
        frameCount: newFrameCount,
        lastInferenceMs: inferenceMs,
        fps: currentFps,
      );
    } catch (e) {
      debugPrint('Error processing camera frame: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Preprocesses a camera image to grayscale format for the model.
  ///
  /// This method:
  /// 1. Extracts pixel data from the camera image
  /// 2. Converts RGB to grayscale using luminance weighting
  /// 3. Resizes/crops the image to match the model input dimensions
  ///
  /// @param image The raw camera image to process.
  void _preprocessImageToGrayscale(CameraImage image) {
    if (image.planes.isEmpty) return;

    final Uint8List pixelBytes = image.planes[0].bytes;
    final int bytesPerRow = image.planes[0].bytesPerRow;
    final int imgWidth = image.width;
    final int imgHeight = image.height;

    // Calculate target dimensions (preserve aspect ratio, crop to model size).
    final int targetW = math.min(imgWidth, _modelWidth);
    final int targetH = math.min(imgHeight, _modelHeight);

    // Convert RGB to grayscale using luminance weights:
    // Gray = (0.299 * R) + (0.587 * G) + (0.114 * B)
    // Using fixed-point arithmetic for performance.
    int outIndex = 0;
    for (int y = 0; y < targetH; y++) {
      final int rowOffset = y * bytesPerRow;
      for (int x = 0; x < targetW; x++) {
        final int px = rowOffset + (x * 4); // BGRA format.
        final int b0 = pixelBytes[px];
        final int b1 = pixelBytes[px + 1];
        final int b2 = pixelBytes[px + 2];
        final int gray = (77 * b2 + 150 * b1 + 29 * b0) >> 8;
        _inputBuffer[outIndex++] = gray & 0xFF;
      }
    }
  }

  /// Postprocesses model outputs to extract detected faces.
  ///
  /// This method:
  /// 1. Decodes confidence scores, bounding boxes, and landmarks from model outputs
  /// 2. Applies confidence threshold filtering
  /// 3. Scales coordinates back to the original image dimensions
  /// 4. Applies Non-Maximum Suppression (NMS) to remove duplicate detections
  ///
  /// @param scoreThreshold Minimum confidence score to keep a detection.
  /// @param previewWidth The original width of the preview frame.
  /// @param previewHeight The original height of the preview frame.
  ///
  /// @return A list of detected faces with bounding boxes, confidence scores, and landmarks.
  List<DetectedFace> _postprocessOutputs({
    required double scoreThreshold,
    required double previewWidth,
    required double previewHeight,
  }) {
    final List<DetectedFace> rawCandidates = [];

    // Quantization parameters for the Qualcomm model.
    const double scoreScale = 0.02639160491526127;
    const int scoreZeroPoint = 191;
    const double boxScale = 0.2910420894622803;
    const int boxZeroPoint = 10;
    const double lmScale = 0.1509857177734375;
    const int lmZeroPoint = 102;

    // Iterate through each grid cell.
    for (int r = 0; r < _gridRows; r++) {
      for (int c = 0; c < _gridCols; c++) {
        final int cellIdx = (r * _gridCols) + c;

        // Decode confidence score using quantization parameters.
        final int rawScore = _outputScoreBuffer[cellIdx];
        if (rawScore <= scoreZeroPoint) continue; // Skip low-confidence cells.

        final double logit = (rawScore - scoreZeroPoint) * scoreScale;
        final double confidence = 1.0 / (1.0 + math.exp(-logit));
        if (confidence < scoreThreshold) continue;

        // Decode bounding box coordinates.
        final int boxOffset = cellIdx * 4;
        final double leftDist = (_outputBoxBuffer[boxOffset] - boxZeroPoint) * boxScale;
        final double topDist = (_outputBoxBuffer[boxOffset + 1] - boxZeroPoint) * boxScale;
        final double rightDist = (_outputBoxBuffer[boxOffset + 2] - boxZeroPoint) * boxScale;
        final double bottomDist = (_outputBoxBuffer[boxOffset + 3] - boxZeroPoint) * boxScale;

        // Convert to pixel coordinates.
        final double leftPx = (c - leftDist) * 8.0;
        final double topPx = (r - topDist) * 8.0;
        final double rightPx = (c + rightDist) * 8.0;
        final double bottomPx = (r + bottomDist) * 8.0;

        // Normalize coordinates to [0, 1] range.
        final double xmin = (leftPx / _modelWidth).clamp(0.0, 1.0);
        final double ymin = (topPx / _modelHeight).clamp(0.0, 1.0);
        final double xmax = (rightPx / _modelWidth).clamp(0.0, 1.0);
        final double ymax = (bottomPx / _modelHeight).clamp(0.0, 1.0);

        // Scale to preview dimensions.
        final rect = Rect.fromLTRB(
          xmin * previewWidth,
          ymin * previewHeight,
          xmax * previewWidth,
          ymax * previewHeight,
        );

        // Decode facial landmarks (5 points: eyes, nose, mouth corners).
        final int lmOffset = cellIdx * 10;
        final List<Offset> landmarks = [];
        for (int k = 0; k < 5; k++) {
          final double lmXOffset = (_outputLandmarkBuffer[lmOffset + k] - lmZeroPoint) * lmScale;
          final double lmYOffset = (_outputLandmarkBuffer[lmOffset + 5 + k] - lmZeroPoint) * lmScale;

          final double lmPxX = (c + lmXOffset) * 8.0;
          final double lmPxY = (r + lmYOffset) * 8.0;

          final double normLmX = (lmPxX / _modelWidth).clamp(0.0, 1.0);
          final double normLmY = (lmPxY / _modelHeight).clamp(0.0, 1.0);

          landmarks.add(Offset(normLmX * previewWidth, normLmY * previewHeight));
        }

        rawCandidates.add(
          DetectedFace(
            boundingBox: rect,
            confidence: confidence,
            landmarks: landmarks,
          ),
        );
      }
    }

    // Apply Non-Maximum Suppression to remove duplicate detections.
    return _applyNMS(rawCandidates, iouThreshold: 0.3);
  }

  /// Applies Non-Maximum Suppression (NMS) to remove duplicate detections.
  ///
  /// NMS works by:
  /// 1. Sorting detections by confidence score (highest first)
  /// 2. Iteratively selecting the highest confidence detection
  /// 3. Removing any other detections with high IoU overlap
  ///
  /// @param candidates The list of candidate detections.
  /// @param iouThreshold The IoU threshold for suppression.
  ///
  /// @return A filtered list of detections with duplicates removed.
  List<DetectedFace> _applyNMS(
    List<DetectedFace> candidates, {
    required double iouThreshold,
  }) {
    if (candidates.isEmpty) return [];

    // Sort by confidence score (descending).
    candidates.sort((a, b) => b.confidence.compareTo(a.confidence));
    final List<DetectedFace> selected = [];

    // Iteratively select the best detections.
    for (final cand in candidates) {
      bool keep = true;
      for (final sel in selected) {
        // Calculate IoU with each selected detection.
        if (_calculateIoU(cand.boundingBox, sel.boundingBox) > iouThreshold) {
          keep = false;
          break;
        }
      }
      if (keep) {
        selected.add(cand);
        // Limit to 10 faces for performance.
        if (selected.length >= 10) break;
      }
    }

    return selected;
  }

  /// Calculates the Intersection over Union (IoU) of two bounding boxes.
  ///
  /// IoU measures the overlap between two boxes. Values range from 0.0
  /// (no overlap) to 1.0 (perfect overlap).
  ///
  /// @param a The first bounding box.
  /// @param b The second bounding box.
  ///
  /// @return The IoU score as a double between 0.0 and 1.0.
  double _calculateIoU(Rect a, Rect b) {
    final Rect intersection = a.intersect(b);
    if (intersection.width <= 0 || intersection.height <= 0) {
      return 0.0;
    } else {
      final double intersectionArea = intersection.width * intersection.height;
      final double unionArea = (a.width * a.height) + (b.width * b.height) - intersectionArea;
      return unionArea <= 0 ? 0.0 : intersectionArea / unionArea;
    }
  }

  @override
  void dispose() {
    // Clean up resources.
    value.controller?.stopImageStream();
    value.controller?.dispose();

    _interpreter?.close();

    super.dispose();
  }
}
