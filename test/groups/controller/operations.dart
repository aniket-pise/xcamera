// File Path: xcamera/test/groups/controller/operations.dart

part of '../../xcamera_test.dart';

/// Test runner class that validates camera controller operational behavior
/// including streaming, picture capture, and state transitions.
///
/// Handles complex async scenarios and ensures proper state management
/// during operational lifecycle events.
class ControllerOperationsTestRunner {
  /// Tests the complete image streaming lifecycle including:
  /// - Starting image stream and receiving frames
  /// - Taking pictures during active streaming
  /// - Pausing and resuming stream state
  /// - Validating state transitions throughout lifecycle
  ///
  /// This test coordinates multiple async operations and validates
  /// complex state transitions in the controller.
  ///
  /// Parameters:
  /// - controller: Initialized CameraController to test
  ///
  /// Throws: Various CameraException types if operations fail
  static Future<void> runStreamingLifecycleTest(CameraController controller) async {
    // Tracks if the stream callback has been executed to prevent re-entry
    bool callbackExecuted = false;

    // Completer to coordinate async test assertions within stream callback
    Completer<void> callbackDone = Completer<void>();

    try {
      // Pre-condition validation: Stream should not be active initially
      expect(controller.isImageStreaming.value, isFalse, reason: 'Stream should not be active before starting');
      expect(controller.isStreamingPaused.value, isTrue, reason: 'Stream should be paused initially');

      // Act: Start the image stream with validation callback
      await controller.startImageStream((Image image) async {
        // Prevent multiple callback executions in case of rapid frame delivery
        if (callbackExecuted) return;
        callbackExecuted = true;

        try {
          // Validate received image frame
          expect(image, isA<Image>(), reason: 'Stream should deliver valid Image objects');

          // Test picture capture during active streaming
          await _testPictureCaptureDuringStreaming(controller);

          // Test stream pause/resume functionality
          await _testStreamPauseResume(controller);
        } finally {
          // Signal completion of callback test logic
          callbackDone.complete();
        }
      });

      // Wait for stream callback to complete its test assertions
      await callbackDone.future;
    } catch (e) {
      // Log any errors for debugging test failures
      print('Streaming lifecycle test error: $e');

      // Ensure stream is stopped and resources are cleaned up on error
      await _cleanupOnError(controller);
      rethrow;
    }
  }

  /// Tests taking pictures while image streaming is active.
  /// Validates that picture capture:
  /// - Works during active streaming
  /// - Properly manages takingPicture state flag
  /// - Returns valid XFile object
  ///
  /// Parameters:
  /// - controller: CameraController with active image stream
  static Future<void> _testPictureCaptureDuringStreaming(CameraController controller) async {
    // Pre-condition: Not currently taking picture
    expect(controller.isTakingPicture.value, isFalse, reason: 'Should not be taking picture initially');

    // Act: Take picture during active streaming
    final pictureFile = await controller.takePicture();

    // Assert: Validate picture capture results
    expect(pictureFile, isA<XFile>(), reason: 'takePicture should return XFile');
    expect(controller.isTakingPicture.value, isFalse, reason: 'Taking picture flag should be reset after capture');

    // Assert: Streaming should remain active after picture capture
    expect(controller.isImageStreaming.value, isTrue, reason: 'Streaming should continue after picture capture');
    expect(controller.isStreamingPaused.value, isFalse, reason: 'Streaming should not be paused after picture capture');
  }

  /// Tests pausing and resuming image streaming functionality.
  /// Validates that:
  /// - Pausing sets correct state flags
  /// - Resuming restores streaming state
  /// - Controller remains initialized throughout
  ///
  /// Parameters:
  /// - controller: CameraController with active image stream
  static Future<void> _testStreamPauseResume(CameraController controller) async {
    // Act & Assert: Pause streaming and validate state
    await controller.pauseStreaming();
    expect(controller.isStreamingPaused.value, isTrue, reason: 'Stream should be paused after pauseStreaming()');
    expect(controller.isImageStreaming.value, isTrue, reason: 'Image streaming flag should remain true when paused');

    // Act & Assert: Resume streaming and validate state
    await controller.resumeStreaming();
    expect(controller.isInitialized.value, isTrue, reason: 'Controller should remain initialized after resume');
    expect(controller.isStreamingPaused.value, isFalse, reason: 'Stream should not be paused after resumeStreaming()');
    expect(controller.isImageStreaming.value, isFalse, reason: 'Image streaming flag should be false after resume');
  }

  /// Ensures proper cleanup of streaming resources when tests fail.
  /// Stops image streaming and validates cleanup was successful.
  ///
  /// Parameters:
  /// - controller: CameraController that may have active streaming
  static Future<void> _cleanupOnError(CameraController controller) async {
    if (controller.isImageStreaming.value) {
      await controller.stopImageStream();
      expect(controller.isImageStreaming.value, isFalse, reason: 'Stream should be stopped after cleanup');
    }
  }
}
