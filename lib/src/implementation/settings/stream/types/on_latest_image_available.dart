// File Path: xcamera/lib/src/implementation/settings/stream/types/on_latest_image_available.dart

part of '../stream.dart';

/// Signature for a callback that is invoked each time a new frame becomes
/// available from the active camera stream.
///
/// The callback provides an [Image] object containing the most recent frame
/// captured by the camera, which can be used for tasks such as preview
/// rendering, image processing, or computer vision.
///
/// Used internally by the camera stream system to notify listeners whenever
/// a new frame is captured and ready for use.
typedef OnLatestImageAvailable = void Function(Image image);
