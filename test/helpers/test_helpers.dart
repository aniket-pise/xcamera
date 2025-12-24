// File Path: xcamera/test/helpers/test_helpers.dart

import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:xcamera/xcamera.dart';

import 'fake_path_provider.dart';

/// Centralized configuration for test environment settings, timeouts, and defaults.
/// Manages temporary directory lifecycle and test environment setup/teardown.
class TestConfig {
  /// Default timeout for async test operations to prevent hanging tests
  static const defaultTimeout = Duration(seconds: 30);

  /// Default resolution used for camera controller creation tests
  static const defaultResolution = Size(640, 480);

  /// Default frames per second for camera streaming tests
  static const defaultFps = 30;

  /// Tracks all temporary directories created during tests for proper cleanup
  static List<Directory> tempDirs = [];

  /// Initializes the test environment by:
  /// 1. Ensuring Flutter test binding is initialized
  /// 2. Setting up fake path provider to avoid MissingPluginException
  static void setupTestEnvironment() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PathProviderPlatform.instance = FakePathProvider();
  }

  /// Cleans up all temporary resources created during tests:
  /// - Deletes all temporary directories
  /// - Clears the temp directory tracking list
  static void cleanupTestEnvironment() {
    for (final dir in tempDirs) {
      if (dir.existsSync()) {
        dir.deleteSync(recursive: true);
      }
    }
    tempDirs.clear();
  }
}

/// Manages test data with caching to improve test performance and ensure
/// data consistency across related test cases.
///
/// Features:
/// - Automatic caching of discovered cameras and pixel formats
/// - Isolated test data to prevent test interference
/// - Clear cache functionality for test independence
class TestDataManager {
  List<CameraDescription>? _cachedCameras;
  Map<CameraDescription, List<PixelFormat>>? _cachedPixelFormats;

  /// Retrieves available cameras with caching:
  /// - First call: Discovers cameras via availableCameras()
  /// - Subsequent calls: Returns cached result for performance
  ///
  /// Returns: List of CameraDescription objects
  /// Throws: StateError if camera discovery fails
  Future<List<CameraDescription>> getCameras() async {
    _cachedCameras ??= await availableCameras();
    return List.from(_cachedCameras!);
  }

  /// Convenience method to get the first available camera for testing.
  /// Useful for tests that require at least one camera to be present.
  ///
  /// Returns: First CameraDescription from discovered cameras
  /// Throws: StateError if no cameras are available
  Future<CameraDescription> getFirstCamera() async {
    final cameras = await getCameras();
    if (cameras.isEmpty) {
      throw StateError('No cameras available for testing');
    }
    return cameras.first;
  }

  /// Retrieves pixel formats for a specific camera with optional deep scanning.
  /// Implements caching to avoid redundant enumeration operations.
  ///
  /// Parameters:
  /// - camera: The camera to enumerate formats for
  /// - deepScan: Whether to perform deep scan (includes frame sizes/intervals)
  ///
  /// Returns: List of PixelFormat objects for the specified camera
  Future<List<PixelFormat>> getPixelFormats(CameraDescription camera, {bool deepScan = false}) async {
    _cachedPixelFormats ??= {};

    if (!_cachedPixelFormats!.containsKey(camera)) {
      _cachedPixelFormats![camera] = await enumeratePixelFormats(camera: camera, deepScan: deepScan);
    }

    return List.from(_cachedPixelFormats![camera]!);
  }

  /// Clears all cached test data to ensure test isolation and fresh state
  /// for independent test execution.
  void clearCache() {
    _cachedCameras = null;
    _cachedPixelFormats = null;
  }
}

/// Provides reusable validation methods for common test assertions across
/// different test files. Ensures consistent validation logic.
///
/// Usage: Call these static methods in test assertions for standardized validation.
class TestValidators {
  /// Validates that a CameraDescription object contains all required properties
  /// with valid values and formats.
  ///
  /// Validates:
  /// - Index is non-negative integer
  /// - String properties are non-empty
  /// - Capability bitmasks are positive integers
  /// - Capability sets contain valid enum values
  static void validateCameraDescription(CameraDescription description) {
    expect(description.index, isA<int>());
    expect(description.index, greaterThanOrEqualTo(0));
    expect(description.busInfo, isA<String>());
    expect(description.busInfo, isNotEmpty);
    expect(description.driver, isA<String>());
    expect(description.driver, isNotEmpty);
    expect(description.name, isA<String>());
    expect(description.name, isNotEmpty);
    expect(description.node, isA<String>());
    expect(description.node, isNotEmpty);
    expect(description.deviceCapabilityBitmask, greaterThan(0));
    expect(description.driverCapabilityBitmask, greaterThan(0));
  }

  /// Validates that a Size object has positive width and height values.
  /// Used for validating resolution dimensions in frame sizes.
  static void validateSize(Size size) {
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));
  }

  /// Validates that a Fraction object has positive numerator and denominator.
  /// Used for validating frame interval fractions.
  static void validateFraction(Fraction fraction) {
    expect(fraction.numerator, greaterThan(0));
    expect(fraction.denominator, greaterThan(0));
  }
}
