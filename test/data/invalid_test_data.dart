// File Path: xcamera/test/data/invalid_test_data.dart

import 'dart:ui';

/// Centralized repository of invalid test data constants used for testing
/// error conditions, boundary cases, and exception handling.
///
/// Organized by data type and invalid scenario for easy discovery and usage.
/// Using these constants ensures consistent invalid data testing across
/// all test files and makes test intent clear.
class InvalidTestData {
  /// Empty device node string for testing empty input validation
  static const String emptyDeviceNode = '';

  /// Non-existent device node path for testing device not found scenarios
  static const String nonExistentDeviceNode = '/dev/nonexistent_video_device';

  /// Zero value pixel format bitmask for testing zero input validation
  static const int invalidPixelFormatBitmaskZero = 0;

  /// Negative value pixel format bitmask for testing negative input validation
  static const int invalidPixelFormatBitmaskNegative = -1;

  /// Zero-sized dimensions for testing zero dimension validation
  static const Size invalidSizeZero = Size.zero;

  /// Negative width dimension for testing negative dimension validation
  static const Size invalidSizeNegativeWidth = Size(-640, 480);

  /// Negative height dimension for testing negative dimension validation
  static const Size invalidSizeNegativeHeight = Size(640, -480);

  /// Zero FPS value for testing zero frame rate validation
  static const int invalidFpsZero = 0;

  /// Negative FPS value for testing negative frame rate validation
  static const int invalidFpsNegative = -30;

  /// Zero buffer count for testing zero buffer validation
  static const int invalidBufferCountZero = 0;

  /// Negative buffer count for testing negative buffer validation
  static const int invalidBufferCountNegative = -1;
}
