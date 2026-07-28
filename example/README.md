# XCamera Example Applications

This directory contains complete, production-ready example applications demonstrating the capabilities of the **`xcamera`** Flutter plugin.

## Available Examples

### 1. Basic Camera Preview (`lib/main.dart`)
A clean baseline example demonstrating core camera initialization and live video preview rendering.

* **Features**:
  * Discovering host video capture devices using `availableCameras()`.
  * Initializing a `CameraController` with resolution presets (`ResolutionPreset.max`).
  * Dynamic camera device switching via a dropdown selector.
  * Live hardware-accelerated video stream preview using the `CameraPreview` widget.
* **Run Command**:
  ```bash
  flutter run -t lib/main.dart -d linux
  ```

### 2. Photo & H.264 Video Capture (`lib/media_capture_example.dart`)
A full-featured media capture application showcasing photo taking and H.264 video recording capabilities.

* **Features**:
  * **Photo Snapshots**: Capture still PNG photos using `takePicture()` returning cross-platform `XFile` objects.
  * **H.264 Video Recording**: Record videos to MP4 files using `startVideoRecording(enableAudio: true)`.
  * **Pause & Resume**: Temporarily suspend (`pauseVideoRecording()`) and resume (`resumeVideoRecording()`) active video recording sessions.
  * **Video Finalization**: Finalize and save recorded MP4 videos using `stopVideoRecording()`.
  * **Live Controls & Thumbnails**: Real-time recording timer ticker and media preview badges.
* **Run Command**:
  ```bash
  flutter run -t lib/media_capture_example.dart -d linux
  ```

### 3. Real-Time AI Face Detection (`lib/face_detection_example.dart`)
An advanced Computer Vision / AI example performing real-time face detection using Qualcomm's `face_detection.tflite` model and `tflite_flutter`.

* **Features**:
  * **Zero-Copy Image Preprocessing**: Streams live camera frames via `startImageStream()` and processes `planes[0].bytes` directly into single-channel grayscale input tensors (`[1, 480, 640, 1]`).
  * **Qualcomm AI Hub Decoding**: Implements official anchor decoding formulas for grid-relative bounding box offsets (`left`, `top`, `right`, `bottom`).
  * **Custom Overlays**: Renders raw bounding box overlays using `FaceOverlayPainter` matched to 640x480 preview aspect ratio.
  * **Telemetry Panel**: Real-time performance monitoring showing live FPS, model inference latency (ms), face detection count, and total processed frames.
* **Run Command**:
  ```bash
  flutter run -t lib/face_detection_example.dart -d linux
  ```
