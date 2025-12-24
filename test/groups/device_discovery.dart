// File Path: xcamera/test/groups/device_discovery.dart

part of '../xcamera_test.dart';

/// Test runner class that validates lists of discovered camera devices.
/// Performs comprehensive validation of camera metadata including:
/// - Basic list structure and integrity
/// - Individual camera property validation
/// - Capability bitmask and enum validation
///
/// Handles empty camera lists gracefully as a valid test scenario.
/// It performs a comprehensive validation of camera metadata and handles
/// empty camera lists gracefully.
class DeviceDiscoveryTestRunner {
  /// Executes the complete device discovery validation pipeline:
  /// 1. Validates the list structure and type
  /// 2. Handles empty list scenario gracefully
  /// 3. Validates each camera description in the list
  ///
  /// Parameters:
  /// - descriptions: List of CameraDescription objects to validate
  static void run(List<CameraDescription> descriptions) {
    _validateListStructure(descriptions);

    if (descriptions.isEmpty) {
      print('No cameras detected — skipping metadata validation.');
      return;
    }

    _validateCameraDescriptions(descriptions);
  }

  /// Validates that the provided descriptions parameter is a valid list:
  /// - Not null
  /// - Correct type `List<CameraDescription>`
  ///
  /// This is the first validation step to ensure we have valid data to work with.
  static void _validateListStructure(List<CameraDescription> descriptions) {
    expect(descriptions, isNotNull);
    expect(descriptions, isA<List<CameraDescription>>());
  }

  /// Iterates through each camera description and validates its properties.
  /// Applies the same validation rules to every camera in the list.
  ///
  /// Parameters:
  /// - descriptions: List of CameraDescription objects to validate
  static void _validateCameraDescriptions(List<CameraDescription> descriptions) {
    for (final description in descriptions) {
      _validateCameraDescription(description);
    }
  }

  /// Validates all properties of a single CameraDescription object:
  /// - Basic properties (index, strings)
  /// - Capability bitmasks and sets
  ///
  /// Parameters:
  /// - description: Individual CameraDescription object to validate
  /// index, string properties, and capabilities.
  static void _validateCameraDescription(CameraDescription description) {
    // Validate basic properties
    expect(description.index, isA<int>());
    expect(description.index, greaterThanOrEqualTo(0));

    // Validate string properties
    _validateStringProperty(description.busInfo, 'busInfo');
    _validateStringProperty(description.driver, 'driver');
    _validateStringProperty(description.driverVersion, 'driverVersion');
    _validateStringProperty(description.name, 'name');
    _validateStringProperty(description.node, 'node');

    // Validate capabilities
    _validateCapabilities(description);
  }

  /// Validates that a string property is not empty and has correct type.
  /// Provides descriptive error messages for test failure diagnosis.
  ///
  /// Parameters:
  /// - value: The string value to validate
  /// - propertyName: Name of the property for error reporting
  static void _validateStringProperty(String value, String propertyName) {
    expect(value, isA<String>(), reason: '$propertyName should be a String');
    expect(value, isNotEmpty, reason: '$propertyName should not be empty');
  }

  /// Validates camera capability properties including:
  /// - Device and driver capability bitmasks
  /// - Capability enum sets
  ///
  /// Parameters:
  /// - description: CameraDescription containing capabilities to validate
  static void _validateCapabilities(CameraDescription description) {
    expect(description.deviceCapabilityBitmask, isA<int>());
    expect(description.deviceCapabilityBitmask, greaterThan(0));
    expect(description.driverCapabilityBitmask, isA<int>());
    expect(description.driverCapabilityBitmask, greaterThan(0));

    expect(description.deviceCapabilities, isNotNull);
    expect(description.deviceCapabilities, everyElement(isA<DeviceCapability>()));
    expect(description.driverCapabilities, isNotNull);
    expect(description.driverCapabilities, everyElement(isA<DeviceCapability>()));
  }
}
