// File Path: xcamera/test/xcamera.dart

import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';
import 'package:xcamera/src/ffi/enum/enum.dart';

import 'data/invalid_test_data.dart';
import 'data/test_data_factory.dart';
import 'helpers/test_helpers.dart';

part 'groups/device_discovery.dart';
part 'groups/controller/creation.dart';
part 'groups/controller/lifecycle.dart';
part 'groups/controller/operations.dart';
part 'groups/enumeration/frame_interval.dart';
part 'groups/enumeration/frame_sizes.dart';
part 'groups/enumeration/pixel_format.dart';

/// Main Test Suite Entry Point
///
/// Orchestrates the complete XCamera plugin test suite with proper
/// environment setup, test isolation, and resource cleanup.
///
/// Test Organization:
/// - Device Discovery: Camera detection and metadata validation
/// - Pixel Format Enumeration: Format discovery and validation
/// - Frame Size Enumeration: Resolution discovery and validation
/// - Frame Interval Enumeration: FPS range discovery and validation
/// - Controller Tests: Creation, lifecycle, and operational tests
void main() {
  /// Configures the test environment before any tests run:
  /// - Initializes Flutter test bindings
  /// - Sets up fake path provider to avoid plugin exceptions
  /// - Prepares temporary directory management
  setUpAll(() {
    TestConfig.setupTestEnvironment();
  });

  /// Cleans up test environment after all tests complete:
  /// - Deletes all temporary directories created during tests
  /// - Releases any held resources
  /// - Ensures clean state for subsequent test runs
  tearDownAll(() {
    TestConfig.cleanupTestEnvironment();
  });

  /// Comprehensive test suite organized by functional areas to ensure
  /// complete coverage of XCamera plugin functionality.
  group('XCamera Plugin Tests', () {
    /// Manages test data with isolation to prevent test interference.
    /// Each test group gets fresh data instances.
    late TestDataManager testDataManager;

    setUp(() {
      testDataManager = TestDataManager();
    });

    tearDown(() async {
      testDataManager.clearCache();
    });

    /// Tests camera device discovery functionality including:
    /// - Camera detection and enumeration
    /// - Metadata validation for discovered devices
    /// - Empty camera list handling
    group('Device Discovery', () {
      test('should discover available cameras and validate metadata', () async {
        // Arrange & Act: Discover available cameras
        final cameras = await testDataManager.getCameras();

        // Assert: Validate discovered camera metadata
        DeviceDiscoveryTestRunner.run(cameras);
      });
    });

    /// Tests pixel format enumeration functionality including:
    /// - Format discovery for specific cameras
    /// - Deep and shallow scan validation
    /// - Error handling for invalid devices
    group('Pixel Format Enumeration', () {
      late CameraDescription testCamera;

      setUp(() async {
        testCamera = await testDataManager.getFirstCamera();
      });

      test('should throw CameraException for non-existent device', () {
        // Arrange: Create non-existent camera description
        final nonExistentCamera = TestDataFactory.createNonExistentCamera();

        // Act & Assert: Verify proper exception for invalid device
        expect(
          () async => await enumeratePixelFormats(camera: nonExistentCamera),
          throwsA(isA<CameraException>()),
        );
      });

      test('should enumerate pixel formats without deep scan', () async {
        // Act: Enumerate formats without deep scan
        final formats = await testDataManager.getPixelFormats(testCamera, deepScan: false);

        // Assert: Validate enumerated formats
        PixelFormatTestRunner.run(formats, deepScan: false);
      });

      test('should enumerate pixel formats with deep scan', () async {
        // Act: Enumerate formats with deep scan
        final formats = await testDataManager.getPixelFormats(testCamera, deepScan: true);

        // Assert: Validate enumerated formats with recursive size validation
        PixelFormatTestRunner.run(formats, deepScan: true);
      });
    });

    /// Tests frame size enumeration functionality including:
    /// - Resolution discovery for specific formats
    /// - Size type validation (discrete, continuous, stepwise)
    /// - Error handling for invalid parameters
    group('Frame Size Enumeration', () {
      late CameraDescription testCamera;
      late List<PixelFormat> testPixelFormats;

      setUp(() async {
        testCamera = await testDataManager.getFirstCamera();
        testPixelFormats = await testDataManager.getPixelFormats(testCamera);
      });

      test('should throw appropriate exceptions for invalid inputs', () {
        // Act & Assert: Validate error handling for invalid inputs
        FrameSizeTestRunner.runInvalidInputTests(
          validDeviceNode: testCamera.node,
          validPixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
        );
      });

      test('should enumerate frame sizes without deep scan', () async {
        // Act: Enumerate frame sizes without deep scan
        final sizes = await enumerateFrameSizes(
          deviceNode: testCamera.node,
          pixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
        );

        // Assert: Validate enumerated frame sizes
        FrameSizeTestRunner.run(sizes, deepScan: false);
      });

      test('should enumerate frame sizes with deep scan', () async {
        // Act: Enumerate frame sizes with deep scan
        final sizes = await enumerateFrameSizes(
          deviceNode: testCamera.node,
          pixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
          deepScan: true,
        );

        // Assert: Validate enumerated frame sizes with recursive interval validation
        FrameSizeTestRunner.run(sizes, deepScan: true);
      });
    });

    /// Tests frame interval enumeration functionality including:
    /// - FPS range discovery for specific formats and sizes
    /// - Interval type validation (discrete, continuous, stepwise)
    /// - Error handling for invalid parameters
    group('Frame Interval Enumeration', () {
      late CameraDescription testCamera;
      late List<PixelFormat> testPixelFormats;

      setUp(() async {
        testCamera = await testDataManager.getFirstCamera();
        testPixelFormats = await testDataManager.getPixelFormats(testCamera);
      });

      test('should throw appropriate exceptions for invalid inputs', () async {
        // Arrange: Get valid frame size for testing
        final frameSizes = await enumerateFrameSizes(
          deviceNode: testCamera.node,
          pixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
        );

        final validFrameSize = frameSizes.first.discrete!;

        // Act & Assert: Validate error handling for invalid inputs
        FrameIntervalTestRunner.runInvalidInputTests(
          validDeviceNode: testCamera.node,
          validPixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
          validFrameSize: validFrameSize,
        );
      });

      test('should enumerate frame intervals for a specific format and size', () async {
        // Arrange: Get valid frame size for interval enumeration
        final frameSizes = await enumerateFrameSizes(
          deviceNode: testCamera.node,
          pixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
        );

        final validFrameSize = frameSizes.first.discrete!;

        // Act: Enumerate frame intervals
        final intervals = await enumerateFrameIntervals(
          deviceNode: testCamera.node,
          pixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
          frameSize: validFrameSize,
        );

        // Assert: Validate enumerated frame intervals
        FrameIntervalTestRunner.run(intervals);
      });
    });

    /// Tests CameraController functionality including:
    /// - Controller creation and initialization
    /// - Streaming operations and state management
    /// - Picture capture functionality
    /// - Resource cleanup and disposal
    group('Camera Controller', () {
      late CameraDescription testCamera;
      late List<PixelFormat> testPixelFormats;

      setUp(() async {
        testCamera = await testDataManager.getFirstCamera();
        testPixelFormats = await testDataManager.getPixelFormats(testCamera);
      });

      /// Tests controller creation under various conditions including
      /// invalid inputs, auto-detection, and full specification.
      group('Creation', () {
        test('should throw appropriate exceptions for invalid inputs', () {
          // Act & Assert: Validate error handling for invalid creation parameters
          ControllerCreationTestRunner.runInvalidInputTests(
            validCamera: testCamera,
            validPixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
          );
        });

        test('should succeed with fully specified parameters', () async {
          // Act: Create controller with full specification
          final controller = await ControllerCreationTestRunner.createWithFullSpecification(
            camera: testCamera,
            pixelFormatBitmask: testPixelFormats.first.pixelFormatBitmask,
          );

          // Cleanup: Ensure controller is disposed after test
          await controller.dispose();
        });

        test('should succeed with auto-detected settings', () async {
          // Act: Create controller with auto-detected settings
          final controller = await ControllerCreationTestRunner.createWithAutoDetection(testCamera);

          // Cleanup: Ensure controller is disposed after test
          await controller.dispose();
        });
      });

      /// Tests controller lifecycle management including initialization,
      /// state validation, and error conditions.
      group('Lifecycle', () {
        test('methods should behave correctly on uninitialized controller', () async {
          // Arrange: Create but do not initialize controller
          final controller = await CameraController.create(testCamera);

          // Act & Assert: Validate method behavior on uninitialized controller
          await ControllerLifecycleTestRunner.runUninitializedControllerTest(controller);

          // Cleanup: Ensure controller is disposed after test
          await controller.dispose();
        });

        test('initialize() should throw ArgumentError for invalid bufferCount', () async {
          // Arrange: Create controller for testing
          final controller = await CameraController.create(testCamera);

          // Act & Assert: Validate buffer count validation
          expect(
            () async => await controller.initialize(bufferCount: 0),
            throwsA(isA<ArgumentError>()),
          );

          expect(
            () async => await controller.initialize(bufferCount: -1),
            throwsA(isA<ArgumentError>()),
          );

          // Cleanup: Ensure controller is disposed after test
          await controller.dispose();
        });

        test('initialize() should correctly initialize the controller', () async {
          // Arrange: Create controller for testing
          final controller = await CameraController.create(testCamera);

          // Act: Initialize the controller
          await controller.initialize();

          // Assert: Validate controller is properly initialized
          expect(controller.isInitialized.value, isTrue);

          // Cleanup: Ensure controller is disposed after test
          await controller.dispose();
        });

        test('initialize() should throw when called on initialized controller', () async {
          // Arrange: Create and initialize controller
          final controller = await CameraController.create(testCamera);
          await controller.initialize();

          // Act & Assert: Validate double initialization prevention
          expect(
            () async => await controller.initialize(),
            throwsA(isA<StreamInitializationException>()),
          );

          // Cleanup: Ensure controller is disposed after test
          await controller.dispose();
        });
      });

      /// Tests controller operational functionality including streaming,
      /// picture capture, pause/resume, and error conditions.
      group('Operations', () {
        late CameraController controller;

        setUp(() async {
          // Create and initialize controller for operational tests
          controller = await CameraController.create(testCamera);
          await controller.initialize();
        });

        tearDown(() async {
          // Ensure controller is properly disposed after each test
          await controller.dispose();
        });

        test('should handle image streaming lifecycle correctly', () async {
          // Act & Assert: Validate complete streaming lifecycle
          await ControllerOperationsTestRunner.runStreamingLifecycleTest(controller);
        });

        test('takePicture() should throw when stream is not active', () async {
          // Act & Assert: Validate picture capture requires active stream
          expect(
            () => controller.takePicture(),
            throwsA(isA<StreamCaptureException>()),
          );
        });

        test('dispose() should clean up all resources correctly', () async {
          // Act & Assert: Validate proper resource cleanup
          await ControllerLifecycleTestRunner.runDisposeTest(controller);
        });
      });
    });
  });
}
