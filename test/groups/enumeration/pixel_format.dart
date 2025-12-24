// File Path: xcamera/test/groups/enumeration/pixel_format.dart

part of '../../xcamera_test.dart';

/// Test runner class that validates lists of enumerated pixel formats.
/// Performs comprehensive validation including:
/// - Basic format properties and metadata
/// - Buffer type and format bitmask validation
/// - Recursive frame size validation for deep scans
///
/// Supports both shallow and deep enumeration scenarios.
class PixelFormatTestRunner {
  /// Executes the complete pixel format validation pipeline:
  /// 1. Validates the list structure and type
  /// 2. Handles empty list scenario gracefully
  /// 3. Validates each pixel format in the list
  /// 4. Optionally performs recursive frame size validation for deep scans
  ///
  /// Parameters:
  /// - formats: List of PixelFormat objects to validate
  /// - deepScan: Whether deep scan was performed (enables recursive validation)
  static void run(List<PixelFormat> formats, {bool deepScan = false}) {
    _validateListStructure(formats);

    if (formats.isEmpty) {
      print('No pixel formats detected — skipping validation.');
      return;
    }

    _validatePixelFormats(formats, deepScan: deepScan);
  }

  /// Validates that the provided formats parameter is a valid list:
  /// - Not null
  /// - Correct type `List<PixelFormat>`
  ///
  /// This is the first validation step to ensure we have valid data to work with.
  static void _validateListStructure(List<PixelFormat> formats) {
    expect(formats, isNotNull);
    expect(formats, isA<List<PixelFormat>>());
  }

  /// Iterates through each pixel format and validates its properties.
  /// Applies recursive frame size validation for deep scan scenarios.
  ///
  /// Parameters:
  /// - formats: List of PixelFormat objects to validate
  /// - deepScan: Whether to perform recursive frame size validation
  static void _validatePixelFormats(List<PixelFormat> formats, {bool deepScan = false}) {
    for (final format in formats) {
      _validatePixelFormat(format, deepScan: deepScan);
    }
  }

  /// Validates all properties of a single PixelFormat object:
  /// - Buffer type and description
  /// - Index, mBus code, and bitmask values
  /// - Recursive frame size validation for deep scans
  ///
  /// Parameters:
  /// - format: Individual PixelFormat object to validate
  /// - deepScan: Whether to validate frame sizes recursively
  static void _validatePixelFormat(PixelFormat format, {bool deepScan = false}) {
    // Validate buffer type is a valid enum value
    expect(format.bufferType, isA<BufferType>(), reason: 'Buffer type should be a valid BufferType enum');

    // Validate description is non-empty string
    expect(format.description, isA<String>(), reason: 'Description should be a String');
    expect(format.description, isNotEmpty, reason: 'Description should not be empty');

    // Validate numeric properties
    _validateNumericProperties(format);

    // Perform recursive frame size validation for deep scans
    if (deepScan && format.frameSizes != null) {
      _validateFrameSizesRecursively(format.frameSizes!);
    }
  }

  /// Validates all numeric properties of a pixel format including:
  /// - Index (non-negative integer)
  /// - mBus code (non-negative integer)
  /// - Pixel format bitmask (positive integer)
  ///
  /// Parameters:
  /// - format: PixelFormat containing numeric properties to validate
  static void _validateNumericProperties(PixelFormat format) {
    expect(format.index, isA<int>(), reason: 'Index should be an integer');
    expect(format.index, greaterThanOrEqualTo(0), reason: 'Index should be non-negative');

    expect(format.mBusCode, isA<int>(), reason: 'mBusCode should be an integer');
    expect(format.mBusCode, greaterThanOrEqualTo(0), reason: 'mBusCode should be non-negative');

    expect(format.pixelFormatBitmask, isA<int>(), reason: 'Pixel format bitmask should be an integer');
    expect(format.pixelFormatBitmask, greaterThan(0), reason: 'Pixel format bitmask should be positive');
  }

  /// Performs recursive validation of frame sizes when deep scan is enabled.
  /// This ensures that the entire format → size → interval hierarchy is validated.
  ///
  /// Parameters:
  /// - frameSizes: List of FrameSize objects to validate recursively
  static void _validateFrameSizesRecursively(List<FrameSize> frameSizes) {
    FrameSizeTestRunner.run(frameSizes);
  }
}
