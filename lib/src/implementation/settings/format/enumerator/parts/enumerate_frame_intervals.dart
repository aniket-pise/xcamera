// File Path: xcamera/lib/src/implementation/settings/format/enumerator/parts/enumerate_frame_intervals.dart

part of '../enumerator.dart';

/// Used to get supported frame intervals (e.g., frame rates) for a specific
/// resolution and pixel format on a device.
///
/// Parameters:
/// - [deviceNode]: Path to the video device (e.g., '/dev/video0').
/// - [pixelFormatBitmask]: Pixel format to query (as an integer).
/// - [frameSize]: Resolution to query frame intervals for.
///
/// Throws:
///   - [ArgumentError] if [deviceNode] is empty, [pixelFormatBitmask] is invalid,
///     or [frameSize] has non-positive dimensions.
///   - [DeviceOpenException] if the camera device cannot be opened.
///   - [FrameIntervalEnumerationException] if the enumeration process fails.
Future<List<FrameInterval>> enumerateFrameIntervals({
  required String deviceNode,
  required int pixelFormatBitmask,
  required Size frameSize,
}) async {
  // Step 1: Validate that the device node is not empty.
  if (deviceNode.isEmpty) {
    throw ArgumentError('Device node cannot be empty.');
  }

  // Step 2: Validate the provided pixel format bitmask.
  if (pixelFormatBitmask <= 0) {
    throw ArgumentError('Pixel format bitmask must be greater than 0. Provided: $pixelFormatBitmask');
  }

  // Step 3: Validate the provided frame size.
  if (frameSize.width <= 0 || frameSize.height <= 0) {
    throw ArgumentError('Frame size width and height must be greater than 0. Provided: $frameSize');
  }

  // Step 4: Initialize result list
  final List<FrameInterval> frameIntervals = <FrameInterval>[];

  try {
    // Step 5: Load native camera library
    final DynamicLibrary library = await openNativeLibrary();

    try {
      // Step 6: Initialize controller and enumerator from native library
      final CameraDeviceController deviceController = CameraDeviceController.fromLibrary(library);
      final CameraFormatEnumerator formatEnumerator = CameraFormatEnumerator.fromLibrary(library);

      // Step 7: Convert device node string to native Utf8 pointer
      final Pointer<Utf8> deviceNodePointer = deviceNode.toNativeUtf8();

      try {
        // Step 8: Attempt to open the device using its node
        final int fileDescriptor = deviceController.openDevice(deviceNodePointer);

        // Step 9: If opening fails, throw an exception
        if (fileDescriptor < 0) {
          throw DeviceOpenException(
            message: 'Failed to open device node: $deviceNode',
          );
        }

        try {
          // Step 10: Enumerate frame intervals using the open file descriptor
          frameIntervals.addAll(
            await _enumerateFrameIntervals(
              fileDescriptor: fileDescriptor,
              pixelFormatBitmask: pixelFormatBitmask,
              frameSize: frameSize,
              formatEnumerator: formatEnumerator,
            ),
          );
        } catch (exception) {
          // Step 11: Re-throw exceptions during frame interval enumeration
          rethrow;
        } finally {
          // Step 12: Close the file descriptor after use
          deviceController.closeDevice(fileDescriptor);
        }
      } catch (exception) {
        // Step 13: Re-throw exceptions during device opening
        rethrow;
      } finally {
        // Step 14: Free the native memory for the device node string
        calloc.free(deviceNodePointer);
      }
    } catch (exception) {
      // Step 15: Re-throw exceptions related to controller/enumerator setup
      rethrow;
    } finally {
      // Step 16: Close the dynamic library and perform cleanup
      library.close();
      await nativeLibraryCleanup();
    }
  } catch (exception) {
    // Step 17: Re-throw any top-level exceptions
    rethrow;
  }

  // Step 18: Return final list of supported frame intervals
  return frameIntervals;
}

/// Internal method to enumerate supported frame intervals for a given
/// pixel format and frame size.
///
/// This method uses native FFI bindings to call into a C++ library that
/// provides access to hardware-level format capabilities.
Future<List<FrameInterval>> _enumerateFrameIntervals({
  required int fileDescriptor,
  required int pixelFormatBitmask,
  required Size frameSize,
  required CameraFormatEnumerator formatEnumerator,
}) async {
  // Step 1: Initialize list to hold available frame intervals
  final List<FrameInterval> frameIntervals = <FrameInterval>[];

  try {
    // Step 2: Allocate memory for pointer to frame interval array
    final Pointer<Pointer<FrameIntervalEnum>> frameIntervalsPointer = calloc<Pointer<FrameIntervalEnum>>();

    // Step 3: Validate successful allocation
    if (frameIntervalsPointer == nullptr) {
      throw MemoryAllocationException(
        message: 'Failed to allocate memory for frame intervals pointer',
      );
    }

    // Step 4: Allocate memory for frame interval count
    final Pointer<Int32> frameIntervalsCountPointer = calloc<Int32>();

    // Step 5: Validate successful allocation
    if (frameIntervalsCountPointer == nullptr) {
      // Free previously allocated frameIntervalsPointer
      calloc.free(frameIntervalsPointer);

      throw MemoryAllocationException(
        message: 'Failed to allocate memory for frame intervals count pointer',
      );
    }

    try {
      // Step 6: Call native function to enumerate supported frame intervals
      final CameraFormatEnumeratorStatus? enumeratorStatus = CameraFormatEnumeratorStatusExtension.fromValue(
        formatEnumerator.enumerateFrameIntervals(
          fileDescriptor,
          pixelFormatBitmask,
          frameSize.width.toInt(),
          frameSize.height.toInt(),
          frameIntervalsPointer,
          frameIntervalsCountPointer,
        ),
      );

      // Step 7: Validate enumeration success
      if (enumeratorStatus == null || enumeratorStatus != CameraFormatEnumeratorStatus.success) {
        throw FrameIntervalEnumerationException(
          message: '${enumeratorStatus?.message ?? 'Frame interval enumeration failed'} (${enumeratorStatus?.name ?? 'unknown'})',
        );
      }

      // Step 8: Extract pointer and count of enumerated frame intervals
      final (Pointer<FrameIntervalEnum> frameIntervalsList, int frameIntervalsCount) = (
        frameIntervalsPointer.value,
        frameIntervalsCountPointer.value,
      );

      // Step 9: Loop through all enumerated frame intervals
      for (int index = 0; index < frameIntervalsCount; index++) {
        // Get the frame interval at the current index from the native list
        final FrameIntervalEnum frameInterval = frameIntervalsList[index];

        // Convert the raw interval type value to a readable enum
        final FrameIntervalType frameIntervalType = FrameIntervalTypesExtension.fromValue(frameInterval.type);

        // Step 10: Convert native struct to Dart object and add to list
        frameIntervals.add(
          FrameInterval(
            index: frameInterval.index,
            frameSize: Size(frameInterval.width.toDouble(), frameInterval.height.toDouble()),
            pixelFormatBitmask: frameInterval.pixelFormat,
            type: frameIntervalType,
            interval: () {
              // Extracts the union-like interval value from the FrameInterval model.
              final FrameIntervalUnion interval = frameInterval.interval;

              // Maps the internal interval structure to a unified tuple based on the interval type.
              switch (frameIntervalType) {
                case FrameIntervalType.discrete:
                  // For discrete intervals, extract the numerator and denominator.
                  return (
                    discrete: (
                      numerator: interval.discrete.numerator,
                      denominator: interval.discrete.denominator,
                    ),
                    continuous: null,
                    stepwise: null,
                  );
                case FrameIntervalType.continuous:
                  return (
                    discrete: null,
                    continuous: () {
                      // Extract the stepwise structure for use as a continuous interval.
                      final FrameIntervalStepwise stepwiseInterval = interval.stepwise;

                      // Convert stepwise min and max into a continuous range.
                      return (
                        min: (
                          numerator: stepwiseInterval.min.numerator,
                          denominator: stepwiseInterval.min.denominator,
                        ),
                        max: (
                          numerator: stepwiseInterval.max.numerator,
                          denominator: stepwiseInterval.max.denominator,
                        ),
                      );
                    }(),
                    stepwise: null,
                  );
                case FrameIntervalType.stepwise:
                  return (
                    discrete: null,
                    continuous: null,
                    stepwise: () {
                      // Extract the full stepwise interval definition.
                      final FrameIntervalStepwise stepwiseInterval = interval.stepwise;

                      // Return the stepwise structure with min, max, and step values.
                      return (
                        min: (
                          numerator: stepwiseInterval.min.numerator,
                          denominator: stepwiseInterval.min.denominator,
                        ),
                        max: (
                          numerator: stepwiseInterval.max.numerator,
                          denominator: stepwiseInterval.max.denominator,
                        ),
                        step: (
                          numerator: stepwiseInterval.step.numerator,
                          denominator: stepwiseInterval.step.denominator,
                        ),
                      );
                    }(),
                  );
                case FrameIntervalType.unknown:
                  // For unknown types, return all interval fields as null.
                  return (
                    discrete: null,
                    continuous: null,
                    stepwise: null,
                  );
              }
            }(),
          ),
        );
      }
    } catch (exception) {
      // Step 11: Re-throw any exception during enumeration
      rethrow;
    } finally {
      // Step 12: Free memory used by native enumeration results
      if (frameIntervalsPointer.value != nullptr) {
        formatEnumerator.releaseFrameIntervals(frameIntervalsPointer.value);
      }

      // Step 13: Free manually allocated memory
      if (frameIntervalsPointer != nullptr) calloc.free(frameIntervalsPointer);
      if (frameIntervalsCountPointer != nullptr) calloc.free(frameIntervalsCountPointer);
    }
  } catch (exception) {
    // Step 14: Re-throw top-level exception
    rethrow;
  }

  // Step 15: Return list of valid frame intervals
  return frameIntervals;
}
