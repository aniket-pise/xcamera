# XCamera

[![pub package](https://img.shields.io/pub/v/xcamera.svg)](https://pub.dev/packages/xcamera)
[![Platform Support](https://img.shields.io/badge/platform-linux-blue.svg)](https://flutter.dev)

A high-performance, lightweight Flutter camera plugin built exclusively for **Linux** platforms.

It uses a Clean Architecture design with Flutter **Method Channels**, **Event Channels**, and **Flutter Textures** to provide efficient real-time camera streaming with low CPU and memory overhead.

## Features

- **Device Discovery:** Enumerate connected camera devices and their hardware capabilities.
- **High-Performance Live Preview:** Render real-time camera streams using optimized Flutter Textures.
- **Video Recording:** Capture and encode video in H.264 format with optional AAC audio support, producing standard MP4 files.
- **Configurable Audio Recording:** Enable or disable audio capture using the `enableAudio` setting.
- **Multi-Camera Support:** Create multiple `CameraController` instances to preview and record from multiple camera devices simultaneously.
- **Raw Stream Access:** Access raw image frames directly in Dart for processing, computer vision, or custom analytics.

## Prerequisites

To build and compile the native C++ engine, ensure the following tools and development headers are installed on your Linux host:

```bash
sudo apt update
sudo apt install -y libgtk-3-dev libudev-dev libopenh264-dev libyuv-dev
```

## Platform Support

This package is designed **exclusively for Linux** (requires Kernel headers and V4L2 subsystem). It is **not supported** on Windows, macOS, Android, or iOS.

## Native Implementation & Dependencies

The native Linux C++ library is built directly into the app bundle using CMake. It leverages:
* **Video4Linux2 (V4L2)**: Low-level Linux video capture.
* **OpenH264**: Real-time H.264 video compression (system package dependency).
* **VisualOn AAC Encoder (`vo-aacenc`)**: Bundled locally in `third_party/` for offline-ready compilation.
* **miniaudio & minimp4**: Low-overhead microphone recording and container muxing (bundled locally in `third_party/`).
* **libyuv**: High-speed pixel format conversions (system package dependency).
