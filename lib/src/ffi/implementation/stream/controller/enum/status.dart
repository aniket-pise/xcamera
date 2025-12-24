// File Path: xcamera/lib/src/ffi/implementation/stream/controller/enum/status.dart

/// Enumerates all possible status codes for stream controller operations.
///
/// These values directly correspond to their native C++ counterparts
/// and are used for FFI communication between Dart and the native
/// stream controller layer. Each value represents either a successful
/// operation or a specific error condition encountered during the
/// initialization, streaming, or frame capture process.
enum CameraStreamControllerStatus {
  /// Operation completed successfully.
  success,

  /// One or more input parameters were invalid or null.
  invalidArgument,

  /// Failed to set the desired frame format on the device.
  setFormatError,

  /// Received unexpected or corrupted frame data.
  unexpectedDataError,

  /// Error occurred during pixel format conversion.
  formatConversionError,

  /// Failed to request video buffers from the device.
  requestBufferError,

  /// Failed to query buffer information from the device.
  queryBufferError,

  /// Not enough memory available for buffer allocation.
  insufficientMemory,

  /// Failed to memory-map device buffers.
  memoryMapFailure,

  /// Failed to queue buffer for video capture.
  queueBufferError,

  /// Failed to start the video stream.
  streamOnError,

  /// No new frame available within the timeout period.
  noFrameAvailable,

  /// Failed to dequeue a frame buffer from the device.
  dequeueBufferError,

  /// Failed to stop the video stream.
  streamOffError,
}

/// Extension methods for [CameraStreamControllerStatus] to support native FFI conversions.
///
/// Provides helper utilities for converting between Dart enum values
/// and their corresponding native integer representations, as well as
/// retrieving human-readable error messages for diagnostic use.
extension CameraStreamControllerStatusExtension on CameraStreamControllerStatus {
  /// Converts the [CameraStreamControllerStatus] enum to its corresponding native `int` value.
  ///
  /// These integer values exactly match the C++ enum definitions and
  /// are used when passing status codes between Dart and native code.
  int get value {
    switch (this) {
      case CameraStreamControllerStatus.success:
        return 0x000000;
      case CameraStreamControllerStatus.invalidArgument:
        return 0x000001;
      case CameraStreamControllerStatus.setFormatError:
        return 0x000002;
      case CameraStreamControllerStatus.unexpectedDataError:
        return 0x000003;
      case CameraStreamControllerStatus.formatConversionError:
        return 0x000004;
      case CameraStreamControllerStatus.requestBufferError:
        return 0x000005;
      case CameraStreamControllerStatus.queryBufferError:
        return 0x000006;
      case CameraStreamControllerStatus.insufficientMemory:
        return 0x000007;
      case CameraStreamControllerStatus.memoryMapFailure:
        return 0x000008;
      case CameraStreamControllerStatus.queueBufferError:
        return 0x000009;
      case CameraStreamControllerStatus.streamOnError:
        return 0x00000A;
      case CameraStreamControllerStatus.noFrameAvailable:
        return 0x00000B;
      case CameraStreamControllerStatus.dequeueBufferError:
        return 0x00000C;
      case CameraStreamControllerStatus.streamOffError:
        return 0x00000D;
    }
  }

  /// Converts a native integer [value] to its corresponding [CameraStreamControllerStatus].
  ///
  /// Returns `null` if the provided integer does not match any known status code.
  /// This method is primarily used to decode integer values received from
  /// native C++ code into Dart enum representations for safer handling.
  static CameraStreamControllerStatus? fromValue(int? value) {
    if (value != null) {
      for (final status in CameraStreamControllerStatus.values) {
        if (status.value == value) {
          return status;
        }
      }
    }
    return null;
  }

  /// Retrieves a human-readable message describing the current status code.
  ///
  /// Provides descriptive feedback that explains the meaning of the current
  /// status. Returns an empty string for [CameraStreamControllerStatus.success].
  String get message {
    switch (this) {
      case CameraStreamControllerStatus.success:
        return '';
      case CameraStreamControllerStatus.invalidArgument:
        return 'Invalid arguments provided to stream controller';
      case CameraStreamControllerStatus.setFormatError:
        return 'Failed to set video format on device';
      case CameraStreamControllerStatus.unexpectedDataError:
        return 'Received unexpected or corrupted frame data';
      case CameraStreamControllerStatus.formatConversionError:
        return 'Failed to convert frame format to ARGB';
      case CameraStreamControllerStatus.requestBufferError:
        return 'Failed to request video buffers from device';
      case CameraStreamControllerStatus.queryBufferError:
        return 'Failed to query buffer information from device';
      case CameraStreamControllerStatus.insufficientMemory:
        return 'Insufficient memory for buffer allocation';
      case CameraStreamControllerStatus.memoryMapFailure:
        return 'Failed to memory-map device buffers';
      case CameraStreamControllerStatus.queueBufferError:
        return 'Failed to queue buffer for video capture';
      case CameraStreamControllerStatus.streamOnError:
        return 'Failed to start video stream';
      case CameraStreamControllerStatus.noFrameAvailable:
        return 'No frame available within timeout period';
      case CameraStreamControllerStatus.dequeueBufferError:
        return 'Failed to dequeue frame buffer from device';
      case CameraStreamControllerStatus.streamOffError:
        return 'Failed to stop video stream';
    }
  }
}
