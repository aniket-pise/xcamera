// File Path: xcamera/lib/src/implementation/settings/format/enumerator/parts/enumerate_frame_sizes.dart

part of '../enumerator.dart';

/// Enumerates the supported frame sizes for a given camera device and pixel format.
///
/// This function queries the camera device to determine all available resolutions
/// (frame sizes) for a specific pixel format. It can perform a `deepScan` to
/// discover frame sizes that are not explicitly advertised by the driver but
/// are still supported.
///
/// Parameters:
///   - [deviceNode]: The path to the camera device node (e.g., '/dev/video0').
///   - [pixelFormatBitmask]: The bitmask of the pixel format to query. Must be
///     greater than 0.
///   - [deepScan]: If `true`, performs an exhaustive search for supported frame
///     sizes, which may be slower but more comprehensive. Defaults to `false`.
///
/// Returns:
///   A `Future` that completes with a list of [FrameSize] objects, each
///   representing a supported resolution.
///
/// Throws:
///   - [ArgumentError] if [deviceNode] is empty or [pixelFormatBitmask] is
///     zero or negative.
///   - [DeviceOpenException] if the camera device cannot be opened.
///   - [MemoryAllocationException] if memory allocation for native pointers fails.
///   - [FrameSizeEnumerationException] if the enumeration process fails for
///     other reasons, such as memory allocation issues or native errors.
///   - [FrameIntervalEnumerationException] if `deepScan` is true and the
///     interval enumeration process fails.
Future<List<FrameSize>> enumerateFrameSizes({
  required String deviceNode,
  required int pixelFormatBitmask,
  bool deepScan = false,
}) async {
  // Step 1: Validate that the device node is not empty.
  if (deviceNode.isEmpty) {
    throw ArgumentError('Device node cannot be empty.');
  }

  // Step 2: Validate the provided pixel format bitmask.
  if (pixelFormatBitmask <= 0) {
    throw ArgumentError('Pixel format bitmask must be greater than 0. Provided: $pixelFormatBitmask');
  }

  // Step 3: Initialize the list to hold discovered frame sizes
  final List<FrameSize> frameSizes = <FrameSize>[];

  try {
    // Step 4: Load the native camera library to access device functions
    final DynamicLibrary library = await openNativeLibrary();

    try {
      // Step 5: Create controllers to interact with device and format enumeration
      final CameraDeviceController deviceController = CameraDeviceController.fromLibrary(library);
      final CameraFormatEnumerator formatEnumerator = CameraFormatEnumerator.fromLibrary(library);

      // Step 6: Convert device node path to native UTF8 pointer
      final Pointer<Utf8> deviceNodePointer = deviceNode.toNativeUtf8();

      try {
        // Step 7: Open the camera device to get a valid file descriptor
        final int fileDescriptor = deviceController.openDevice(deviceNodePointer);

        // Step 8: Check if device opened successfully
        if (fileDescriptor < 0) {
          throw DeviceOpenException(
            message: 'Failed to open device at $deviceNode',
          );
        }

        try {
          // Step 9: Enumerate frame sizes using the internal function
          frameSizes.addAll(
            await _enumerateFrameSizes(
              fileDescriptor: fileDescriptor,
              pixelFormatBitmask: pixelFormatBitmask,
              formatEnumerator: formatEnumerator,
              deepScan: deepScan,
            ),
          );
        } catch (exception) {
          // Step 10: Re-throw exceptions from frame size enumeration
          rethrow;
        } finally {
          // Step 11: Always close the device after enumeration
          deviceController.closeDevice(fileDescriptor);
        }
      } catch (exception) {
        // Step 12: Re-throw exceptions related to device operations
        rethrow;
      } finally {
        // Step 13: Free the native UTF8 pointer for the device node string
        calloc.free(deviceNodePointer);
      }
    } catch (exception) {
      // Step 14: Re-throw exceptions from library/controller initialization
      rethrow;
    } finally {
      // Step 15: Close the dynamic library and perform cleanup
      library.close();
      await nativeLibraryCleanup();
    }
  } catch (exception) {
    // Step 16: Re-throw any top-level exceptions caught during the process
    rethrow;
  }

  // Step 17: Return the list of supported frame sizes
  return frameSizes;
}

/// Enumerates supported frame sizes for a given pixel format on the specified device.
///
/// This is an internal function that calls native bindings to retrieve valid
/// discrete and stepwise frame sizes supported by the camera for the given pixel format.
Future<List<FrameSize>> _enumerateFrameSizes({
  required int fileDescriptor,
  required int pixelFormatBitmask,
  required CameraFormatEnumerator formatEnumerator,
  required bool deepScan,
}) async {
  // Step 1: Initialize the result list
  final List<FrameSize> frameSizes = <FrameSize>[];

  try {
    // Step 2: Allocate memory for frame sizes pointer
    final Pointer<Pointer<FrameSizeEnum>> frameSizesPointer = calloc<Pointer<FrameSizeEnum>>();

    // Step 3: Check if memory allocation succeeded
    if (frameSizesPointer == nullptr) {
      throw MemoryAllocationException(
        message: 'Failed to allocate memory for frame sizes pointer',
      );
    }

    // Step 4: Allocate memory for the count of frame sizes
    final Pointer<Int32> frameSizesCountPointer = calloc<Int32>();

    // Step 5: Check if memory allocation for count succeeded
    if (frameSizesCountPointer == nullptr) {
      // Free previously allocated pointer
      calloc.free(frameSizesPointer);

      throw MemoryAllocationException(
        message: 'Failed to allocate memory for frame sizes count pointer',
      );
    }

    try {
      // Step 6: Call native function to enumerate frame sizes
      final CameraFormatEnumeratorStatus? enumeratorStatus = CameraFormatEnumeratorStatusExtension.fromValue(
        formatEnumerator.enumerateFrameSizes(
          fileDescriptor,
          pixelFormatBitmask,
          frameSizesPointer,
          frameSizesCountPointer,
        ),
      );

      // Step 7: Validate if enumeration was successful
      if (enumeratorStatus == null || enumeratorStatus != CameraFormatEnumeratorStatus.success) {
        throw FrameSizeEnumerationException(
          message: '${enumeratorStatus?.message ?? 'Frame size enumeration failed'} (${enumeratorStatus?.name ?? 'unknown'})',
        );
      }

      // Step 8: Extract frame sizes pointer and count
      final (Pointer<FrameSizeEnum> frameSizesList, int frameSizesCount) = (
        frameSizesPointer.value,
        frameSizesCountPointer.value,
      );

      // Step 9: Iterate through all returned frame size entries
      for (int index = 0; index < frameSizesCount; index++) {
        // Get the frame size entry at the current index from the native list
        final FrameSizeEnum frameSize = frameSizesList[index];

        // Convert the raw frame size type to a Dart enum (e.g., discrete or stepwise)
        final FrameSizeType frameSizeType = FrameSizeTypesExtension.fromValue(frameSize.type);

        // Step 10: Create and add a Dart FrameSize object from native struct
        frameSizes.add(
          FrameSize(
            index: frameSize.index,
            pixelFormatBitmask: frameSize.pixelFormat,
            type: frameSizeType,
            size: () {
              // Extract the union-like size representation from the FrameSize model.
              final FrameSizeUnion size = frameSize.size;

              // Convert the frame size data based on its declared type.
              switch (frameSizeType) {
                case FrameSizeType.discrete:
                  // For discrete sizes, directly return the fixed width and height as a Size object.
                  return (
                    discrete: Size(size.discrete.width.toDouble(), size.discrete.height.toDouble()),
                    continuous: null,
                    stepwise: null,
                  );
                case FrameSizeType.continuous:
                  return (
                    discrete: null,
                    continuous: () {
                      // Continuous sizes are often stored internally using a stepwise structure.
                      final FrameSizeStepwise stepwise = size.stepwise;

                      // Convert the min and max dimensions into a ContinuousSize representation.
                      return (
                        min: Size(stepwise.minWidth.toDouble(), stepwise.minHeight.toDouble()),
                        max: Size(
                          stepwise.maxWidth.toDouble(),
                          stepwise.maxHeight.toDouble(),
                        ),
                      );
                    }(),
                    stepwise: null,
                  );
                case FrameSizeType.stepwise:
                  return (
                    discrete: null,
                    continuous: null,
                    stepwise: () {
                      // Stepwise sizes define min, max, and step values for resolution enumeration.
                      final FrameSizeStepwise stepwise = size.stepwise;

                      // Convert all stepwise components into a StepwiseSize representation.
                      return (
                        min: Size(
                          stepwise.minWidth.toDouble(),
                          stepwise.minHeight.toDouble(),
                        ),
                        max: Size(
                          stepwise.maxWidth.toDouble(),
                          stepwise.maxHeight.toDouble(),
                        ),
                        step: Size(
                          stepwise.stepWidth.toDouble(),
                          stepwise.stepHeight.toDouble(),
                        ),
                      );
                    }(),
                  );
                case FrameSizeType.unknown:
                  // For unknown frame size types, return null for all fields.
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

      // Deep scan: enumerate frame intervals for each supported size
      if (deepScan) {
        try {
          for (int index = 0; index < frameSizes.length; index++) {
            if (frameSizes[index].type == FrameSizeType.discrete) {
              // When the frame size is discrete, enumerate the frame intervals
              // specifically for that fixed width and height.
              frameSizes[index] = frameSizes[index].copyWith(
                intervals: await _enumerateFrameIntervals(
                  fileDescriptor: fileDescriptor,
                  pixelFormatBitmask: frameSizes[index].pixelFormatBitmask,
                  frameSize: frameSizes[index].discrete!,
                  formatEnumerator: formatEnumerator,
                ),
              );
            } else if (frameSizes[index].type == FrameSizeType.stepwise) {
              // For stepwise frame sizes, we must iterate through all possible
              // discrete resolutions within the min-max-step ranges, enumerating intervals for each.
              final StepwiseSize? stepwise = frameSizes[index].stepwise;

              // Sanity check
              if (stepwise == null) continue;

              // Collect all frame intervals for every discrete resolution candidate.
              final List<FrameInterval> allIntervals = [];

              // Extract the min, max, and step values for width.
              final double minWidth = stepwise.min.width;
              final double maxWidth = stepwise.max.width;
              final double stepWidth = stepwise.step.width;

              // Extract the min, max, and step values for height.
              final double minHeight = stepwise.min.height;
              final double maxHeight = stepwise.max.height;
              final double stepHeight = stepwise.step.height;

              // Iterate over all resolutions in stepwise range
              for (double width = minWidth; width <= maxWidth; width += stepWidth) {
                for (double height = minHeight; height <= maxHeight; height += stepHeight) {
                  // Create a candidate Size for the current resolution in the loop.
                  final Size candidateSize = Size(width, height);

                  try {
                    // Enumerate intervals for this candidate resolution.
                    final List<FrameInterval> intervals = await _enumerateFrameIntervals(
                      fileDescriptor: fileDescriptor,
                      pixelFormatBitmask: frameSizes[index].pixelFormatBitmask,
                      frameSize: candidateSize,
                      formatEnumerator: formatEnumerator,
                    );

                    // Collect all intervals
                    allIntervals.addAll(intervals);
                  } catch (_) {
                    // Silently skip invalid resolutions
                    continue;
                  }
                }
              }

              // Copy intervals back to the frame size
              frameSizes[index] = frameSizes[index].copyWith(intervals: allIntervals);
            }
          }
        } catch (exception) {
          rethrow;
        }
      }
    } catch (exception) {
      // Step 11: Re-throw any error encountered during enumeration
      rethrow;
    } finally {
      // Step 12: Release memory allocated for frame sizes
      if (frameSizesPointer.value != nullptr) {
        formatEnumerator.releaseFrameSizes(frameSizesPointer.value);
      }

      // Step 13: Free manually allocated pointers
      if (frameSizesPointer != nullptr) calloc.free(frameSizesPointer);
      if (frameSizesCountPointer != nullptr) calloc.free(frameSizesCountPointer);
    }
  } catch (exception) {
    // Step 14: Re-throw top-level exceptions
    rethrow;
  }

  // Step 15: Return the list of supported frame sizes
  return frameSizes;
}
