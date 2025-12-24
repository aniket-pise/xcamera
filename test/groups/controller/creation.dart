// File Path: xcamera/test/groups/controller/creation.dart

part of '../../xcamera_test.dart';

/// Test runner class that validates camera controller creation under various
/// conditions including invalid inputs, auto-detection, and full specification.
///
/// Ensures that controllers are created with correct properties and that
/// invalid parameters are properly rejected.
class ControllerCreationTestRunner {
  /// Tests controller creation with various invalid inputs to ensure proper
  /// error handling and exception throwing.
  ///
  /// Tests invalid:
  /// - Pixel format bitmasks (zero and negative)
  /// - Resolutions (zero and negative dimensions)
  /// - FPS values (zero and negative)
  /// - Non-existent devices
  ///
  /// Parameters:
  /// - validCamera: A valid CameraDescription for positive test cases
  /// - validPixelFormatBitmask: A valid pixel format bitmask for positive tests
  static void runInvalidInputTests({
    required CameraDescription validCamera,
    required int validPixelFormatBitmask,
  }) {
    _testInvalidPixelFormatBitmasks(validCamera);
    _testInvalidResolutions(validCamera, validPixelFormatBitmask);
    _testInvalidFpsValues(validCamera, validPixelFormatBitmask);
    _testNonExistentDevice();
  }

  /// Creates a CameraController with fully specified parameters and validates
  /// that the controller is created with the expected properties.
  ///
  /// Parameters:
  /// - camera: CameraDescription to use for controller creation
  /// - pixelFormatBitmask: Pixel format bitmask to set
  /// - resolution: Resolution to set
  /// - fps: Frames per second to set
  ///
  /// Returns: Created CameraController instance
  /// Throws: Test failure if controller properties don't match specification
  static Future<CameraController> createWithFullSpecification({
    required CameraDescription camera,
    required int pixelFormatBitmask,
    Size resolution = TestConfig.defaultResolution,
    int fps = TestConfig.defaultFps,
  }) async {
    // Create controller with fully specified parameters.
    final controller = await CameraController.create(
      camera,
      pixelFormatBitmask: pixelFormatBitmask,
      resolution: resolution,
      fps: fps,
    );

    // Validate that the controller's properties match the specified parameters.
    _verifyControllerCreation(controller, pixelFormatBitmask, resolution, fps);

    return controller;
  }

  /// Creates a CameraController with auto-detected settings and validates
  /// that the controller is created with valid auto-detected properties.
  ///
  /// Parameters:
  /// - camera: CameraDescription to use for controller creation
  ///
  /// Returns: Created CameraController instance
  /// Throws: Test failure if auto-detected properties are invalid
  static Future<CameraController> createWithAutoDetection(CameraDescription camera) async {
    // Create controller with auto-detected settings.
    final controller = await CameraController.create(camera);

    // Validate that the controller's properties are valid and auto-detected.
    _verifyAutoDetectedController(controller);

    return controller;
  }

  /// Tests controller creation with invalid pixel format bitmasks.
  ///
  /// Parameters:
  /// - validCamera: Valid camera for negative test cases
  static void _testInvalidPixelFormatBitmasks(CameraDescription validCamera) {
    const invalidBitmasks = [
      InvalidTestData.invalidPixelFormatBitmaskZero,
      InvalidTestData.invalidPixelFormatBitmaskNegative,
    ];

    for (final bitmask in invalidBitmasks) {
      expect(
        () => CameraController.create(validCamera, pixelFormatBitmask: bitmask),
        throwsA(isA<ArgumentError>()),
        reason: 'Should throw ArgumentError for invalid pixel format bitmask: $bitmask',
      );
    }
  }

  /// Tests controller creation with invalid resolutions.
  ///
  /// Parameters:
  /// - validCamera: Valid camera for negative test cases
  /// - validPixelFormatBitmask: Valid pixel format bitmask for negative tests
  static void _testInvalidResolutions(CameraDescription validCamera, int validPixelFormatBitmask) {
    const invalidResolutions = [
      InvalidTestData.invalidSizeZero,
      InvalidTestData.invalidSizeNegativeWidth,
      InvalidTestData.invalidSizeNegativeHeight,
    ];

    for (final resolution in invalidResolutions) {
      expect(
        () => CameraController.create(
          validCamera,
          pixelFormatBitmask: validPixelFormatBitmask,
          resolution: resolution,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Should throw ArgumentError for invalid resolution: $resolution',
      );
    }
  }

  /// Tests controller creation with invalid FPS values.
  ///
  /// Parameters:
  /// - validCamera: Valid camera for negative test cases
  /// - validPixelFormatBitmask: Valid pixel format bitmask for negative tests
  static void _testInvalidFpsValues(CameraDescription validCamera, int validPixelFormatBitmask) {
    const invalidFpsValues = [
      InvalidTestData.invalidFpsZero,
      InvalidTestData.invalidFpsNegative,
    ];

    for (final fps in invalidFpsValues) {
      expect(
        () => CameraController.create(
          validCamera,
          pixelFormatBitmask: validPixelFormatBitmask,
          resolution: TestConfig.defaultResolution,
          fps: fps,
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'Should throw ArgumentError for invalid FPS: $fps',
      );
    }
  }

  /// Tests controller creation with a non-existent device.
  ///
  /// Expects a CameraException to be thrown.
  static void _testNonExistentDevice() {
    final nonExistentDevice = TestDataFactory.createNonExistentCamera();

    expect(
      () => CameraController.create(nonExistentDevice),
      throwsA(isA<CameraException>()),
      reason: 'Should throw CameraException for non-existent device',
    );
  }

  /// Verifies that a controller created with full specification has the
  /// expected properties and initial state.
  ///
  /// Parameters:
  /// - controller: Controller to verify
  /// - expectedPixelFormat: Expected pixel format bitmask
  /// - expectedResolution: Expected resolution
  /// - expectedFps: Expected FPS
  static void _verifyControllerCreation(
    CameraController controller,
    int expectedPixelFormat,
    Size expectedResolution,
    int expectedFps,
  ) {
    expect(controller, isNotNull, reason: 'Controller should not be null');
    expect(controller.pixelFormatBitmask, equals(expectedPixelFormat), reason: 'Pixel format should match specified value');
    expect(controller.imageResolution, equals(expectedResolution), reason: 'Resolution should match specified value');

    // Calculate expected frame interval from FPS and verify.
    final expectedFrameInterval = ((1 / expectedFps) * 1000).toInt();
    expect(
      controller.frameInterval,
      equals(expectedFrameInterval),
      reason: 'Frame interval should match calculated value for FPS',
    );

    // Verify initial state flags.
    _verifyInitialControllerState(controller);
  }

  /// Verifies that a controller created with auto-detection has valid
  /// auto-detected properties and initial state.
  ///
  /// Parameters:
  /// - controller: Controller to verify
  static void _verifyAutoDetectedController(CameraController controller) {
    expect(controller, isNotNull, reason: 'Controller should not be null');

    // Auto-detected properties should be valid.
    expect(controller.imageResolution, isA<Size>(), reason: 'Resolution should be auto-detected and valid');
    expect(controller.frameInterval, isA<int>(), reason: 'Frame interval should be auto-detected and valid');
    expect(controller.pixelFormatBitmask, isA<int>(), reason: 'Pixel format should be auto-detected and valid');
    expect(controller.pixelFormatBitmask, greaterThan(0), reason: 'Pixel format bitmask should be positive');

    // Verify initial state flags.
    _verifyInitialControllerState(controller);
  }

  /// Verifies that a newly created controller (before initialization) has
  /// the expected initial state flags.
  ///
  /// Parameters:
  /// - controller: Controller to verify
  static void _verifyInitialControllerState(CameraController controller) {
    expect(controller.isImageStreaming.value, isFalse, reason: 'Image streaming should be false initially');
    expect(controller.isInitialized.value, isFalse, reason: 'Controller should not be initialized initially');
    expect(controller.isStreamingPaused.value, isTrue, reason: 'Streaming should be paused initially');
    expect(controller.isTakingPicture.value, isFalse, reason: 'Picture taking should be false initially');
  }
}
