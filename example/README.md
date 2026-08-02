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
A high-performance Computer Vision example demonstrating face detection using Qualcomm's `face_detection.tflite` model and `tflite_flutter`.

* **Features**:
  * **Zero-Copy Image Preprocessing**: Streams live camera frames via `startImageStream()` and processes `planes[0].bytes` directly into single-channel grayscale input tensors (`[1, 480, 640, 1]`).
  * **Qualcomm AI Hub Decoding**: Implements official anchor decoding formulas for grid-relative bounding box offsets (`left`, `top`, `right`, `bottom`).
  * **Custom Overlays**: Renders raw bounding box overlays using `FaceOverlayPainter` matched to 640x480 preview aspect ratio.
  * **Telemetry Panel**: Real-time performance monitoring showing live FPS, model inference latency (ms), face detection count, and total processed frames.
* **Run Command**:
  ```bash
  flutter run -t lib/face_detection_example.dart -d linux
  ```

### 4. Advanced Camera Controls (`lib/controls_example.dart`)
An advanced controls dashboard demonstrating hardware V4L2 controls, digital zoom panning, assist overlays, and image filters.

* **Features**:
  * **Hardware V4L2 Controls**: Query and adjust hardware parameters (brightness, contrast, focus, exposure, gain, white balance).
  * **Digital Zoom & Pan**: Apply software digital zoom (1.0x to 8.0x) with real-time horizontal and vertical panning (PTZ crop).
  * **Image Filters**: Low-light CLAHE Night Vision enhancement, Green Screen Chroma Key background removal, and Barrel Fisheye correction.
  * **Camera Assist Overlays**: Focus Peaking edge highlights, and Zebra exposure lines.
  * **OSD Watermark**: Overlay customizable dynamic text watermarks and microsecond-accurate timestamps.
  * **Virtual Camera**: Stream processed camera video output to a local virtual webcam device node via `v4l2loopback`.
  * **Telemetry Panel**: Live view of FPS, frame drop count, latency, and bitrate metrics.
* **Run Command**:
  ```bash
  flutter run -t lib/controls_example.dart -d linux
  ```

### 5. Local Server Output & IP Client (`lib/streaming_example.dart`)
A dual-mode network application showcasing local stream server outputs and remote network IP Camera client streaming.

* **Features**:
  * **Local RTSP Stream Server**: Stream H.264 encoded camera feeds over RTSP/TCP to external players (e.g. VLC/FFplay).
  * **Local HTTP MJPEG Stream Server**: Stream MJPEG formatted camera feeds over HTTP directly to web browsers.
  * **IP Camera Stream Client**: Connect to and preview remote RTSP and HTTP network IP cameras using `CameraController.ipCamera(url)`.
* **Run Command**:
  ```bash
  flutter run -t lib/streaming_example.dart -d linux
  ```
