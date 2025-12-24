// File Path: xcamera/test/groups/controller/lifecycle.dart

part of '../../xcamera_test.dart';

/// Test runner class that validates camera controller lifecycle behavior
/// including disposal and method calls on uninitialized controllers.
///
/// Ensures that controllers properly release resources and reset state flags
/// during disposal and handle method calls appropriately before initialization.
class ControllerLifecycleTestRunner {
  /// Validates the disposal process of a CameraController:
  /// 1. Checks pre-condition that controller is initialized
  /// 2. Disposes the controller
  /// 3. Validates that all state flags are reset to default (false) values
  ///
  /// Parameters:
  /// - controller: CameraController to test disposal for
  ///
  /// Throws: Test failure if state flags are not reset correctly
  static Future<void> runDisposeTest(CameraController controller) async {
    // Pre-condition: Ensure the controller is initialized before disposal.
    expect(controller.isInitialized.value, isTrue, reason: 'Controller must be initialized before disposal test');

    // Act: Dispose of the controller to release all resources.
    await controller.dispose();

    // Post-condition: Verify all state flags are reset to false after disposal.
    _verifyPostDisposalState(controller);
  }

  /// Tests method calls on an uninitialized controller to ensure they behave
  /// correctly (either throw appropriate exceptions or complete without error).
  ///
  /// Validates:
  /// - startImageStream throws StreamInitializationException
  /// - takePicture throws StreamInitializationException
  /// - pauseStreaming completes without error
  /// - resumeStreaming completes without error
  /// - dispose completes without error
  ///
  /// Parameters:
  /// - controller: Uninitialized CameraController to test
  static Future<void> runUninitializedControllerTest(CameraController controller) async {
    // Pre-condition: Controller should not be initialized.
    expect(controller.isInitialized.value, isFalse, reason: 'Controller must be uninitialized for this test');

    // Test method calls on uninitialized controller.
    await _testUninitializedMethods(controller);
  }

  /// Verifies that all controller state flags are reset to false after disposal.
  ///
  /// Parameters:
  /// - controller: CameraController that has been disposed
  static void _verifyPostDisposalState(CameraController controller) {
    expect(controller.isImageStreaming.value, isFalse, reason: 'Image streaming flag should be false after disposal');
    expect(controller.isInitialized.value, isFalse, reason: 'Initialized flag should be false after disposal');
    expect(controller.isStreamingPaused.value, isTrue, reason: 'Streaming paused flag should be true after disposal');
    expect(controller.isTakingPicture.value, isFalse, reason: 'Taking picture flag should be false after disposal');
  }

  /// Tests each method on an uninitialized controller and verifies the expected
  /// behavior (exception or successful completion).
  ///
  /// Parameters:
  /// - controller: Uninitialized CameraController to test
  static Future<void> _testUninitializedMethods(CameraController controller) async {
    // Should throw when starting stream on uninitialized controller.
    expect(
      () => controller.startImageStream((_) {}),
      throwsA(isA<StreamInitializationException>()),
      reason: 'startImageStream should throw StreamInitializationException on uninitialized controller',
    );

    // Should throw when taking picture on uninitialized controller.
    expect(
      () async => await controller.takePicture(),
      throwsA(isA<StreamInitializationException>()),
      reason: 'takePicture should throw StreamInitializationException on uninitialized controller',
    );

    // Should complete without error for pause/resume on uninitialized controller.
    expect(controller.pauseStreaming(), completes, reason: 'pauseStreaming should complete on uninitialized controller');
    expect(controller.resumeStreaming(), completes, reason: 'resumeStreaming should complete on uninitialized controller');
    expect(controller.dispose(), completes, reason: 'dispose should complete on uninitialized controller');
  }
}
