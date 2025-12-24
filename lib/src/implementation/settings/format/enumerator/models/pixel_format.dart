// File Path: xcamera/lib/src/implementation/settings/format/enumerator/models/pixel_format.dart

import 'dart:convert';

import 'package:xcamera/src/ffi/enum/enum.dart';

import 'frame_size.dart';

/// Represents a specific pixel format supported by the camera device.
///
/// This class describes how individual pixels are encoded in memory, typically identified
/// by a four-character code (FourCC). Pixel formats determine color encoding, bit depth,
/// and layout, which are critical for interpreting or converting image data.
///
/// It encapsulates both the raw format identifier and its human-readable description,
/// facilitating format negotiation and compatibility checks.
class PixelFormat {
  /// Index of this format in the device's supported format list.
  final int index;

  /// Pixel format as a four-character code (fourcc), e.g., YUV420, MJPG.
  final int pixelFormatBitmask;

  /// Human-readable description of the pixel format.
  final String description;

  /// Type of buffer layout: single-plane or multi-plane.
  final BufferType bufferType;

  /// Bus format code used for hardware-level video transport.
  final int mBusCode;

  /// Optional list of supported frame sizes for this pixel format.
  ///
  /// Each [FrameSize] includes size details and their associated frame intervals.
  final List<FrameSize>? frameSizes;

  /// Creates a new immutable [PixelFormat] describing a camera's pixel encoding.
  ///
  /// This constructor defines the pixel format, buffer layout, bus format, and optional
  /// supported frame sizes for a specific camera device. It is used to interpret
  /// raw image data and ensure compatibility with the selected camera configuration.
  ///
  /// Parameters:
  /// - [index]: Position of this format in the device's supported format list.
  /// - [pixelFormatBitmask]: Four-character code (FourCC) representing the pixel format.
  /// - [description]: Human-readable description of the pixel format (e.g., "YUV420").
  /// - [bufferType]: Indicates the buffer layout type (single-plane or multi-plane).
  /// - [mBusCode]: Hardware-level bus format code used for video transport.
  /// - [frameSizes]: Optional list of supported [FrameSize] objects for this pixel format, including their associated frame intervals.
  const PixelFormat({
    required this.index,
    required this.pixelFormatBitmask,
    required this.description,
    required this.bufferType,
    required this.mBusCode,
    this.frameSizes,
  });

  /// Creates a copy of this [PixelFormat] with optional updated properties.
  ///
  /// Parameters:
  ///   - [frameSizes]: Optional new list of supported frame sizes to associate with this format.
  ///                   Pass `null` to clear existing frame sizes or omit to keep current ones.
  ///
  /// Returns a new immutable [PixelFormat] instance with the updated properties.
  PixelFormat copyWith({List<FrameSize>? frameSizes}) {
    return PixelFormat(
      index: index,
      pixelFormatBitmask: pixelFormatBitmask,
      description: description,
      bufferType: bufferType,
      mBusCode: mBusCode,
      frameSizes: frameSizes,
    );
  }

  /// Converts the fourcc pixel format code to its string representation.
  ///
  /// Returns a 4-character string representing the pixel format.
  /// Example: 0x32315659 → "YUY2"
  String get pixelFormat {
    return String.fromCharCodes([
      (pixelFormatBitmask & 0xFF),
      (pixelFormatBitmask >> 8) & 0xFF,
      (pixelFormatBitmask >> 16) & 0xFF,
      (pixelFormatBitmask >> 24) & 0xFF,
    ]);
  }

  /// Gets whether this format uses multi-plane buffers.
  bool get isMultiPlane => bufferType == BufferType.videoCaptureMplane;

  /// Returns a human-readable, indented JSON string representation of the pixel format.
  ///
  /// Includes pixel format code, description, buffer type, mBusCode, and all supported
  /// frame sizes (if available), each rendered as nested JSON objects parsed from their
  /// respective `toString()` output. Useful for logging, inspection, and debugging.
  @override
  String toString() {
    return const JsonEncoder.withIndent('  ').convert({
      'index': index,
      'pixelFormatBitmask': '0x${pixelFormatBitmask.toRadixString(16).padLeft(8, '0')}',
      'pixelFormat': pixelFormat,
      'description': description,
      'bufferType': bufferType.name,
      'mBusCode': mBusCode,
      'isMultiPlane': isMultiPlane,
      'frameSizes': frameSizes?.map((fs) => jsonDecode(fs.toString())).toList(),
    });
  }
}
