// File Path: xcamera/test/groups/enumeration/frame_intervals.dart

part of '../../xcamera_test.dart';

/// Test runner class that validates lists of enumerated frame intervals.
/// Performs comprehensive validation including:
/// - Basic interval properties and type validation
/// - Type-specific validation (discrete, continuous, stepwise)
/// - Fraction validation for interval values
///
/// Handles complex interval types with different validation rules for each.
class FrameIntervalTestRunner {
  /// Executes the complete frame interval validation pipeline:
  /// 1. Validates the list structure and type
  /// 2. Handles empty list scenario gracefully
  /// 3. Validates each frame interval in the list
  /// 4. Performs type-specific validation based on interval type
  ///
  /// Parameters:
  /// - intervals: List of FrameInterval objects to validate
  static void run(List<FrameInterval> intervals) {
    _validateListStructure(intervals);

    if (intervals.isEmpty) {
      print('No frame intervals detected — skipping validation.');
      return;
    }

    _validateFrameIntervals(intervals);
  }

  /// Tests frame interval enumeration with various invalid inputs to ensure
  /// proper error handling and exception throwing.
  ///
  /// Parameters:
  /// - validDeviceNode: A valid device node for positive test cases
  /// - validPixelFormatBitmask: A valid pixel format bitmask for positive tests
  /// - validFrameSize: A valid frame size for positive test cases
  static void runInvalidInputTests({
    required String validDeviceNode,
    required int validPixelFormatBitmask,
    required Size validFrameSize,
  }) {
    _testInvalidDeviceNodes(validPixelFormatBitmask, validFrameSize);
    _testInvalidPixelFormatBitmasks(validDeviceNode, validFrameSize);
    _testInvalidFrameSizes(validDeviceNode, validPixelFormatBitmask);
  }

  /// Validates that the provided intervals parameter is a valid list:
  /// - Not null
  /// - Correct type `List<FrameInterval>`
  ///
  /// This is the first validation step to ensure we have valid data to work with.
  static void _validateListStructure(List<FrameInterval> intervals) {
    expect(intervals, isNotNull);
    expect(intervals, isA<List<FrameInterval>>());
  }

  /// Iterates through each frame interval and validates its properties.
  /// Applies type-specific validation based on interval type.
  ///
  /// Parameters:
  /// - intervals: List of FrameInterval objects to validate
  static void _validateFrameIntervals(List<FrameInterval> intervals) {
    for (final interval in intervals) {
      _validateFrameInterval(interval);
    }
  }

  /// Validates all properties of a single FrameInterval object:
  /// - Basic properties (index, frame size, pixel format bitmask)
  /// - Type-specific properties based on interval type
  /// - Fraction validation for interval values
  ///
  /// Parameters:
  /// - interval: Individual FrameInterval object to validate
  static void _validateFrameInterval(FrameInterval interval) {
    // Validate basic properties
    expect(interval.index, isA<int>(), reason: 'Interval index should be an integer');
    expect(interval.index, greaterThanOrEqualTo(0), reason: 'Interval index should be non-negative');

    // Validate frame size
    expect(interval.frameSize, isA<Size>(), reason: 'Frame size should be a Size object');
    expect(interval.frameSize.width, greaterThan(0), reason: 'Frame size width should be positive');
    expect(interval.frameSize.height, greaterThan(0), reason: 'Frame size height should be positive');

    // Validate pixel format bitmask
    expect(interval.pixelFormatBitmask, isA<int>(), reason: 'Pixel format bitmask should be an integer');
    expect(interval.pixelFormatBitmask, greaterThan(0), reason: 'Pixel format bitmask should be positive');

    // Validate interval type and perform type-specific validation
    expect(interval.type, isA<FrameIntervalType>(), reason: 'Interval type should be a valid FrameIntervalType enum');
    _validateIntervalTypeSpecificProperties(interval);
  }

  /// Performs validation specific to each frame interval type:
  /// - Discrete: Validates single fraction value
  /// - Continuous: Validates min/max fraction range
  /// - Stepwise: Validates min/max/step fraction progression
  /// - Unknown: No additional validation
  ///
  /// Parameters:
  /// - interval: FrameInterval object with type-specific properties to validate
  static void _validateIntervalTypeSpecificProperties(FrameInterval interval) {
    switch (interval.type) {
      case FrameIntervalType.discrete:
        _validateDiscreteInterval(interval);
        break;
      case FrameIntervalType.continuous:
        _validateContinuousInterval(interval);
        break;
      case FrameIntervalType.stepwise:
        _validateStepwiseInterval(interval);
        break;
      case FrameIntervalType.unknown:
        // No additional validation for unknown types
        break;
    }
  }

  /// Validates discrete frame interval properties:
  /// - discrete property is not null and has correct type
  /// - Numerator and denominator are positive integers
  ///
  /// Parameters:
  /// - interval: FrameInterval object with discrete type
  static void _validateDiscreteInterval(FrameInterval interval) {
    expect(interval.discrete, isNotNull, reason: 'Discrete interval should not be null for discrete type');
    expect(interval.discrete, isA<Fraction>(), reason: 'Discrete property should be a Fraction object');

    expect(interval.discrete!.numerator, greaterThan(0), reason: 'Discrete numerator should be positive');
    expect(interval.discrete!.denominator, greaterThan(0), reason: 'Discrete denominator should be positive');
  }

  /// Validates continuous frame interval properties:
  /// - continuous property is not null and has correct type
  /// - Min and max fractions have positive numerators and denominators
  /// - Min fraction represents slower frame rate than max fraction
  ///
  /// Parameters:
  /// - interval: FrameInterval object with continuous type
  static void _validateContinuousInterval(FrameInterval interval) {
    expect(interval.continuous, isNotNull, reason: 'Continuous interval should not be null for continuous type');
    expect(interval.continuous, isA<ContinuousInterval>(), reason: 'Continuous property should be a ContinuousInterval object');

    // Validate min fraction
    expect(interval.continuous!.min, isA<Fraction>(), reason: 'Min fraction should be a Fraction object');
    expect(interval.continuous!.min.numerator, greaterThan(0), reason: 'Min numerator should be positive');
    expect(interval.continuous!.min.denominator, greaterThan(0), reason: 'Min denominator should be positive');

    // Validate max fraction
    expect(interval.continuous!.max, isA<Fraction>(), reason: 'Max fraction should be a Fraction object');
    expect(interval.continuous!.max.numerator, greaterThan(0), reason: 'Max numerator should be positive');
    expect(interval.continuous!.max.denominator, greaterThan(0), reason: 'Max denominator should be positive');

    // Validate min <= max (min represents slower frame rate = larger interval)
    final minValue = interval.continuous!.min.numerator / interval.continuous!.min.denominator;
    final maxValue = interval.continuous!.max.numerator / interval.continuous!.max.denominator;
    expect(minValue <= maxValue, isTrue, reason: 'Min interval value should be <= max interval value');
  }

  /// Validates stepwise frame interval properties:
  /// - stepwise property is not null and has correct type
  /// - Min, max, and step fractions have positive numerators and denominators
  /// - Step fraction has reasonable values
  ///
  /// Parameters:
  /// - interval: FrameInterval object with stepwise type
  static void _validateStepwiseInterval(FrameInterval interval) {
    expect(interval.stepwise, isNotNull, reason: 'Stepwise interval should not be null for stepwise type');
    expect(interval.stepwise, isA<StepwiseInterval>(), reason: 'Stepwise property should be a StepwiseInterval object');

    // Validate min fraction
    expect(interval.stepwise!.min, isA<Fraction>(), reason: 'Min fraction should be a Fraction object');
    expect(interval.stepwise!.min.numerator, greaterThan(0), reason: 'Min numerator should be positive');
    expect(interval.stepwise!.min.denominator, greaterThan(0), reason: 'Min denominator should be positive');

    // Validate max fraction
    expect(interval.stepwise!.max, isA<Fraction>(), reason: 'Max fraction should be a Fraction object');
    expect(interval.stepwise!.max.numerator, greaterThan(0), reason: 'Max numerator should be positive');
    expect(interval.stepwise!.max.denominator, greaterThan(0), reason: 'Max denominator should be positive');

    // Validate step fraction
    expect(interval.stepwise!.step, isA<Fraction>(), reason: 'Step fraction should be a Fraction object');
    expect(interval.stepwise!.step.numerator, greaterThan(0), reason: 'Step numerator should be positive');
    expect(interval.stepwise!.step.denominator, greaterThan(0), reason: 'Step denominator should be positive');
  }

  /// Tests frame interval enumeration with invalid device nodes to ensure
  /// proper error handling for device access failures.
  ///
  /// Parameters:
  /// - validPixelFormatBitmask: Valid bitmask for negative test cases
  /// - validFrameSize: Valid frame size for negative test cases
  static void _testInvalidDeviceNodes(int validPixelFormatBitmask, Size validFrameSize) {
    // Test empty device node
    expect(
      () async => await enumerateFrameIntervals(
        deviceNode: InvalidTestData.emptyDeviceNode,
        pixelFormatBitmask: validPixelFormatBitmask,
        frameSize: validFrameSize,
      ),
      throwsA(isA<ArgumentError>()),
      reason: 'Should throw ArgumentError for empty device node',
    );

    // Test non-existent device node
    expect(
      () async => await enumerateFrameIntervals(
        deviceNode: InvalidTestData.nonExistentDeviceNode,
        pixelFormatBitmask: validPixelFormatBitmask,
        frameSize: validFrameSize,
      ),
      throwsA(isA<DeviceOpenException>()),
      reason: 'Should throw DeviceOpenException for non-existent device node',
    );
  }

  /// Tests frame interval enumeration with invalid pixel format bitmasks to ensure
  /// proper validation of format parameters.
  ///
  /// Parameters:
  /// - validDeviceNode: Valid device node for negative test cases
  /// - validFrameSize: Valid frame size for negative test cases
  static void _testInvalidPixelFormatBitmasks(String validDeviceNode, Size validFrameSize) {
    const invalidBitmasks = [
      InvalidTestData.invalidPixelFormatBitmaskZero,
      InvalidTestData.invalidPixelFormatBitmaskNegative,
    ];

    for (final bitmask in invalidBitmasks) {
      expect(
        () async => await enumerateFrameIntervals(
          deviceNode: validDeviceNode,
          pixelFormatBitmask: bitmask,
          frameSize: validFrameSize,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Should throw ArgumentError for invalid pixel format bitmask: $bitmask',
      );
    }
  }

  /// Tests frame interval enumeration with invalid frame sizes to ensure
  /// proper validation of size parameters.
  ///
  /// Parameters:
  /// - validDeviceNode: Valid device node for negative test cases
  /// - validPixelFormatBitmask: Valid bitmask for negative test cases
  static void _testInvalidFrameSizes(String validDeviceNode, int validPixelFormatBitmask) {
    const invalidFrameSizes = [
      InvalidTestData.invalidSizeZero,
      InvalidTestData.invalidSizeNegativeWidth,
    ];

    for (final frameSize in invalidFrameSizes) {
      expect(
        () async => await enumerateFrameIntervals(
          deviceNode: validDeviceNode,
          pixelFormatBitmask: validPixelFormatBitmask,
          frameSize: frameSize,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Should throw ArgumentError for invalid frame size: $frameSize',
      );
    }
  }
}
