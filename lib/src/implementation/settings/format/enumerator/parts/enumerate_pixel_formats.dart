// File Path: xcamera/lib/src/implementation/settings/format/enumerator/parts/enumerate_pixel_formats.dart

part of '../enumerator.dart';

/// Used to get supported pixel formats for a specific camera device.
///
/// Parameters:
/// - [camera]: The camera device to query pixel formats from.
/// - [deepScan]: If true, also retrieves frame sizes for each pixel format.
Future<List<PixelFormat>> enumeratePixelFormats({
  required CameraDescription camera,
  bool deepScan = false,
}) async {
  // Step 1: Initialize list to hold discovered pixel formats
  final List<PixelFormat> pixelFormats = <PixelFormat>[];

  try {
    // Step 2: Load the native camera library to access device and format functions
    final DynamicLibrary library = await openNativeLibrary();

    try {
      // Step 3: Initialize controllers for device operations and format enumeration
      final CameraDeviceController deviceController = CameraDeviceController.fromLibrary(library);
      final CameraFormatEnumerator formatEnumerator = CameraFormatEnumerator.fromLibrary(library);

      // Step 4: Convert device node path to native UTF8 pointer
      final Pointer<Utf8> deviceNodePointer = camera.node.toNativeUtf8();

      try {
        // Step 5: Open the camera device to obtain a file descriptor
        final int fileDescriptor = deviceController.openDevice(deviceNodePointer);

        // Step 6: Check if the device was successfully opened
        if (fileDescriptor < 0) {
          throw DeviceOpenException(
            message: 'Failed to open device at ${camera.node}',
          );
        }

        try {
          // Step 7: Allocate memory for format descriptors pointer array
          final Pointer<Pointer<FormatDescriptor>> formatDescriptorsPointer = calloc<Pointer<FormatDescriptor>>();

          // Step 8: Check allocation success for format descriptors pointer
          if (formatDescriptorsPointer == nullptr) {
            throw MemoryAllocationException(
              message: 'Failed to allocate memory for format descriptors pointer',
            );
          }

          // Step 9: Allocate memory for format descriptors count pointer
          final Pointer<Int32> formatDescriptorsCountPointer = calloc<Int32>();

          // Step 10: Check allocation success for format descriptors count pointer
          if (formatDescriptorsCountPointer == nullptr) {
            calloc.free(formatDescriptorsPointer);

            throw MemoryAllocationException(
              message: 'Failed to allocate memory for format descriptors count pointer',
            );
          }

          try {
            // Step 11: Enumerate the supported pixel format descriptors
            final CameraFormatEnumeratorStatus? enumeratorStatus = CameraFormatEnumeratorStatusExtension.fromValue(
              formatEnumerator.enumerateFormatDescriptors(
                fileDescriptor,
                camera.deviceCapabilityBitmask,
                formatDescriptorsPointer,
                formatDescriptorsCountPointer,
              ),
            );

            // Step 12: Validate enumeration success status
            if (enumeratorStatus == null || enumeratorStatus != CameraFormatEnumeratorStatus.success) {
              throw PixelFormatEnumerationException(
                message: '${enumeratorStatus?.message ?? 'Failed to enumerate pixel formats'} (${enumeratorStatus?.name ?? 'unknown'})',
              );
            }

            // Step 13: Extract the list and count of format descriptors from native pointers
            final (Pointer<FormatDescriptor> formatDescriptors, int formatDescriptorsCount) = (
              formatDescriptorsPointer.value,
              formatDescriptorsCountPointer.value,
            );

            // Step 14: Iterate over all format descriptors and convert them to Dart objects
            for (int index = 0; index < formatDescriptorsCount; index++) {
              // Get the current format descriptor from native array
              final FormatDescriptor formatDescriptor = formatDescriptors[index];

              // Convert the native format descriptor into a PixelFormat Dart object and add to list
              pixelFormats.add(
                PixelFormat(
                  index: formatDescriptor.index,
                  pixelFormatBitmask: formatDescriptor.pixelformat,
                  description: String.fromCharCodes(formatDescriptor.description.elements.toList().where((char) => char != 0)),
                  bufferType: BufferTypeExtension.fromValue(formatDescriptor.type),
                  mBusCode: formatDescriptor.mBusCode,
                ),
              );
            }

            // Step 15: If deepScan enabled, retrieve frame sizes for each pixel format
            if (deepScan) {
              try {
                for (int index = 0; index < pixelFormats.length; index++) {
                  pixelFormats[index] = pixelFormats[index].copyWith(
                    frameSizes: await _enumerateFrameSizes(
                      fileDescriptor: fileDescriptor,
                      pixelFormatBitmask: pixelFormats[index].pixelFormatBitmask,
                      formatEnumerator: formatEnumerator,
                      deepScan: deepScan,
                    ),
                  );
                }
              } catch (exception) {
                // Re-throw exceptions from deep scan process
                rethrow;
              }
            }
          } catch (exception) {
            // Re-throw exceptions from enumeration or processing
            rethrow;
          } finally {
            // Step 16: Release native resources allocated for format descriptors
            if (formatDescriptorsPointer.value != nullptr) {
              formatEnumerator.releaseFormatDescriptors(formatDescriptorsPointer.value);
            }

            // Step 17: Free allocated memory for format descriptors pointers to avoid memory leaks
            if (formatDescriptorsPointer != nullptr) calloc.free(formatDescriptorsPointer);
            if (formatDescriptorsCountPointer != nullptr) calloc.free(formatDescriptorsCountPointer);
          }
        } catch (exception) {
          // Re-throw exceptions related to format descriptors allocation or enumeration
          rethrow;
        } finally {
          // Step 18: Always close the camera device after usage
          deviceController.closeDevice(fileDescriptor);
        }
      } catch (exception) {
        // Re-throw exceptions related to device operations
        rethrow;
      } finally {
        // Step 19: Free native memory allocated for device node string
        calloc.free(deviceNodePointer);
      }
    } catch (exception) {
      // Re-throw exceptions related to library/controller initialization
      rethrow;
    } finally {
      // Step 20: Close the dynamic library and perform cleanup
      library.close();
      await nativeLibraryCleanup();
    }
  } catch (exception) {
    // Re-throw any top-level exceptions caught during the process
    rethrow;
  }

  // Step 21: Return the final list of pixel formats supported by the device
  return pixelFormats;
}
