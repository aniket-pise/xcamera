// File Path: xcamera/test/data/test_data_factory.dart

import 'dart:ui';

import 'package:xcamera/src/ffi/enum/enum.dart';
import 'package:xcamera/xcamera.dart';

/// Factory class for creating consistent test data objects across all test files.
/// Provides predefined test objects with sensible defaults and specialized
/// factory methods for edge cases and invalid data scenarios.
///
/// Benefits:
/// - Consistent test data generation
/// - Reduced test code duplication
/// - Easy maintenance of test data defaults
/// - Clear intent through descriptive method names
class TestDataFactory {
  /// Creates a CameraDescription object with sensible test defaults.
  /// All parameters are optional with predefined test values.
  ///
  /// Parameters:
  /// - index: Camera index (default: 0)
  /// - node: Device node path (default: '/dev/video0')
  /// - name: Camera name (default: 'Test Camera')
  /// - driver: Driver name (default: 'test_driver')
  /// - driverVersion: Driver version (default: '1.0.0')
  /// - busInfo: Bus information (default: 'usb-0000:00:14.0-1')
  /// - deviceCapabilityBitmask: Device capabilities (default: 1)
  /// - driverCapabilityBitmask: Driver capabilities (default: 1)
  ///
  /// Returns: Configured CameraDescription object for testing
  static CameraDescription createCameraDescription({
    int index = 0,
    String node = '/dev/video0',
    String name = 'Test Camera',
    String driver = 'test_driver',
    String driverVersion = '1.0.0',
    String busInfo = 'usb-0000:00:14.0-1',
    int deviceCapabilityBitmask = 1,
    int driverCapabilityBitmask = 1,
  }) {
    return CameraDescription(
      index: index,
      node: node,
      name: name,
      driver: driver,
      driverVersion: driverVersion,
      busInfo: busInfo,
      deviceCapabilityBitmask: deviceCapabilityBitmask,
      driverCapabilityBitmask: driverCapabilityBitmask,
      deviceCapabilities: const {},
      driverCapabilities: const {},
    );
  }

  /// Creates a CameraDescription object representing a non-existent camera
  /// for testing error handling and exception paths.
  ///
  /// Returns: CameraDescription configured to simulate non-existent device
  static CameraDescription createNonExistentCamera() {
    return createCameraDescription(
      index: 99,
      node: '/dev/nonexistent_video_device',
      name: 'Non-existent Camera',
      driver: 'fake',
      busInfo: 'fake-bus',
    );
  }

  /// Creates a PixelFormat object with sensible test defaults.
  ///
  /// Parameters:
  /// - index: Format index (default: 0)
  /// - pixelFormatBitmask: Format bitmask (default: 0x0001)
  /// - mBusCode: Media bus code (default: 0x1234)
  /// - description: Format description (default: 'Test Format')
  /// - bufferType: Buffer type (default: BufferType.mmap)
  ///
  /// Returns: Configured PixelFormat object for testing
  static PixelFormat createPixelFormat({
    int index = 0,
    int pixelFormatBitmask = 0x0001,
    int mBusCode = 0x1234,
    String description = 'Test Format',
    BufferType bufferType = BufferType.videoCapture,
  }) {
    return PixelFormat(
      index: index,
      pixelFormatBitmask: pixelFormatBitmask,
      mBusCode: mBusCode,
      description: description,
      bufferType: bufferType,
    );
  }

  /// Creates a Size object with specified dimensions.
  ///
  /// Parameters:
  /// - width: Width dimension (default: 640)
  /// - height: Height dimension (default: 480)
  ///
  /// Returns: Size object with specified dimensions
  static Size createSize({double width = 640, double height = 480}) {
    return Size(width, height);
  }

  /// Creates a Fraction object with specified numerator and denominator.
  ///
  /// Parameters:
  /// - numerator: Fraction numerator (default: 1)
  /// - denominator: Fraction denominator (default: 30)
  ///
  /// Returns: Fraction object with specified values
  static Fraction createFraction({int numerator = 1, int denominator = 30}) {
    return (numerator: numerator, denominator: denominator);
  }
}
