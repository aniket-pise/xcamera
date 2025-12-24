// File Path: xcamera/test/groups/enumeration/frame_sizes.dart

part of '../../xcamera_test.dart';

/// Test runner class that validates lists of enumerated frame sizes.
/// Performs comprehensive validation including:
/// - Basic size properties and type validation
/// - Type-specific validation (discrete, continuous, stepwise)
/// - Recursive frame interval validation when available
///
/// Handles complex size types with different validation rules for each.
class FrameSizeTestRunner {
  /// Executes the complete frame size validation pipeline:
  /// 1. Validates the list structure and type
  /// 2. Handles empty list scenario gracefully
  /// 3. Validates each frame size in the list
  /// 4. Performs type-specific validation based on size type
  /// 5. Optionally performs recursive frame interval validation
  ///
  /// Parameters:
  /// - sizes: List of FrameSize objects to validate
  /// - deepScan: Whether deep scan was performed (affects interval validation)
  static void run(List<FrameSize> sizes, {bool deepScan = false}) {
    _validateListStructure(sizes);

    if (sizes.isEmpty) {
      print('No frame sizes detected — skipping validation.');
      return;
    }

    _validateFrameSizes(sizes, deepScan: deepScan);
  }

  /// Tests frame size enumeration with various invalid inputs to ensure
  /// proper error handling and exception throwing.
  ///
  /// Parameters:
  /// - validDeviceNode: A valid device node for positive test cases
  /// - validPixelFormatBitmask: A valid pixel format bitmask for positive tests
  static void runInvalidInputTests({
    required String validDeviceNode,
    required int validPixelFormatBitmask,
  }) {
    _testInvalidDeviceNodes(validPixelFormatBitmask);
    _testInvalidPixelFormatBitmasks(validDeviceNode);
  }

  /// Validates that the provided sizes parameter is a valid list:
  /// - Not null
  /// - Correct type `List<FrameSize>`
  ///
  /// This is the first validation step to ensure we have valid data to work with.
  static void _validateListStructure(List<FrameSize> sizes) {
    expect(sizes, isNotNull);
    expect(sizes, isA<List<FrameSize>>());
  }

  /// Iterates through each frame size and validates its properties.
  /// Applies type-specific validation and recursive interval validation.
  ///
  /// Parameters:
  /// - sizes: List of FrameSize objects to validate
  /// - deepScan: Whether to perform recursive frame interval validation
  static void _validateFrameSizes(List<FrameSize> sizes, {bool deepScan = false}) {
    for (final size in sizes) {
      _validateFrameSize(size, deepScan: deepScan);
    }
  }

  /// Validates all properties of a single FrameSize object:
  /// - Basic properties (index, pixel format bitmask)
  /// - Type-specific properties based on size type
  /// - Recursive frame interval validation when available
  ///
  /// Parameters:
  /// - size: Individual FrameSize object to validate
  /// - deepScan: Whether to validate frame intervals recursively
  static void _validateFrameSize(FrameSize size, {bool deepScan = false}) {
    // Validate basic properties
    expect(size.index, isA<int>(), reason: 'Size index should be an integer');
    expect(size.index, greaterThanOrEqualTo(0), reason: 'Size index should be non-negative');

    expect(size.pixelFormatBitmask, isA<int>(), reason: 'Pixel format bitmask should be an integer');
    expect(size.pixelFormatBitmask, greaterThan(0), reason: 'Pixel format bitmask should be positive');

    // Validate size type and perform type-specific validation
    expect(size.type, isA<FrameSizeType>(), reason: 'Size type should be a valid FrameSizeType enum');
    _validateSizeTypeSpecificProperties(size);

    // Perform recursive frame interval validation if available
    if (size.frameIntervals != null) {
      _validateFrameIntervalsRecursively(size.frameIntervals!);
    }
  }

  /// Performs validation specific to each frame size type:
  /// - Discrete: Validates single size dimensions
  /// - Continuous: Validates min/max size range
  /// - Stepwise: Validates min/max/step size progression
  /// - Unknown: No additional validation
  ///
  /// Parameters:
  /// - size: FrameSize object with type-specific properties to validate
  static void _validateSizeTypeSpecificProperties(FrameSize size) {
    switch (size.type) {
      case FrameSizeType.discrete:
        _validateDiscreteSize(size);
        break;
      case FrameSizeType.continuous:
        _validateContinuousSize(size);
        break;
      case FrameSizeType.stepwise:
        _validateStepwiseSize(size);
        break;
      case FrameSizeType.unknown:
        // No additional validation for unknown types
        break;
    }
  }

  /// Validates discrete frame size properties:
  /// - discrete property is not null and has correct type
  /// - Width and height are positive integers
  ///
  /// Parameters:
  /// - size: FrameSize object with discrete type
  static void _validateDiscreteSize(FrameSize size) {
    expect(size.discrete, isNotNull, reason: 'Discrete size should not be null for discrete type');
    expect(size.discrete, isA<Size>(), reason: 'Discrete property should be a Size object');

    expect(size.discrete!.width, greaterThan(0), reason: 'Discrete width should be positive');
    expect(size.discrete!.height, greaterThan(0), reason: 'Discrete height should be positive');
  }

  /// Validates continuous frame size properties:
  /// - continuous property is not null and has correct type
  /// - Min and max sizes have positive dimensions
  /// - Min dimensions are less than or equal to max dimensions
  ///
  /// Parameters:
  /// - size: FrameSize object with continuous type
  static void _validateContinuousSize(FrameSize size) {
    expect(size.continuous, isNotNull, reason: 'Continuous size should not be null for continuous type');
    expect(size.continuous, isA<ContinuousSize>(), reason: 'Continuous property should be a ContinuousSize object');

    // Validate min size
    expect(size.continuous!.min, isA<Size>(), reason: 'Min size should be a Size object');
    expect(size.continuous!.min.width, greaterThan(0), reason: 'Min width should be positive');
    expect(size.continuous!.min.height, greaterThan(0), reason: 'Min height should be positive');

    // Validate max size
    expect(size.continuous!.max, isA<Size>(), reason: 'Max size should be a Size object');
    expect(size.continuous!.max.width, greaterThan(0), reason: 'Max width should be positive');
    expect(size.continuous!.max.height, greaterThan(0), reason: 'Max height should be positive');

    // Validate min <= max
    expect(size.continuous!.min.width <= size.continuous!.max.width, isTrue, reason: 'Min width should be <= max width');
    expect(size.continuous!.min.height <= size.continuous!.max.height, isTrue, reason: 'Min height should be <= max height');
  }

  /// Validates stepwise frame size properties:
  /// - stepwise property is not null and has correct type
  /// - Min, max, and step sizes have positive dimensions
  /// - Step dimensions are positive and reasonable
  ///
  /// Parameters:
  /// - size: FrameSize object with stepwise type
  static void _validateStepwiseSize(FrameSize size) {
    expect(size.stepwise, isNotNull, reason: 'Stepwise size should not be null for stepwise type');
    expect(size.stepwise, isA<StepwiseSize>(), reason: 'Stepwise property should be a StepwiseSize object');

    // Validate min size
    expect(size.stepwise!.min, isA<Size>(), reason: 'Min size should be a Size object');
    expect(size.stepwise!.min.width, greaterThan(0), reason: 'Min width should be positive');
    expect(size.stepwise!.min.height, greaterThan(0), reason: 'Min height should be positive');

    // Validate max size
    expect(size.stepwise!.max, isA<Size>(), reason: 'Max size should be a Size object');
    expect(size.stepwise!.max.width, greaterThan(0), reason: 'Max width should be positive');
    expect(size.stepwise!.max.height, greaterThan(0), reason: 'Max height should be positive');

    // Validate step size
    expect(size.stepwise!.step, isA<Size>(), reason: 'Step size should be a Size object');
    expect(size.stepwise!.step.width, greaterThan(0), reason: 'Step width should be positive');
    expect(size.stepwise!.step.height, greaterThan(0), reason: 'Step height should be positive');
  }

  /// Performs recursive validation of frame intervals when available.
  /// This ensures that the entire size → interval hierarchy is validated.
  ///
  /// Parameters:
  /// - intervals: List of FrameInterval objects to validate recursively
  static void _validateFrameIntervalsRecursively(List<FrameInterval> intervals) {
    FrameIntervalTestRunner.run(intervals);
  }

  /// Tests frame size enumeration with invalid device nodes to ensure
  /// proper error handling for device access failures.
  ///
  /// Parameters:
  /// - validPixelFormatBitmask: Valid bitmask for negative test cases
  static void _testInvalidDeviceNodes(int validPixelFormatBitmask) {
    // Test empty device node
    expect(
      () async => await enumerateFrameSizes(
        deviceNode: InvalidTestData.emptyDeviceNode,
        pixelFormatBitmask: validPixelFormatBitmask,
      ),
      throwsA(isA<ArgumentError>()),
      reason: 'Should throw ArgumentError for empty device node',
    );

    // Test non-existent device node
    expect(
      () async => await enumerateFrameSizes(
        deviceNode: InvalidTestData.nonExistentDeviceNode,
        pixelFormatBitmask: validPixelFormatBitmask,
      ),
      throwsA(isA<DeviceOpenException>()),
      reason: 'Should throw DeviceOpenException for non-existent device node',
    );
  }

  /// Tests frame size enumeration with invalid pixel format bitmasks to ensure
  /// proper validation of format parameters.
  ///
  /// Parameters:
  /// - validDeviceNode: Valid device node for negative test cases
  static void _testInvalidPixelFormatBitmasks(String validDeviceNode) {
    const invalidBitmasks = [
      InvalidTestData.invalidPixelFormatBitmaskZero,
      InvalidTestData.invalidPixelFormatBitmaskNegative,
    ];

    for (final bitmask in invalidBitmasks) {
      expect(
        () async => await enumerateFrameSizes(
          deviceNode: validDeviceNode,
          pixelFormatBitmask: bitmask,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Should throw ArgumentError for invalid pixel format bitmask: $bitmask',
      );
    }
  }
}
