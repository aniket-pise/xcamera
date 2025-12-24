// File Path: xcamera/lib/src/implementation/settings/device/device.dart

import 'dart:ffi';
import 'package:ffi/ffi.dart';

import 'package:xcamera/src/ffi/enum/enum.dart';
import 'package:xcamera/src/ffi/implementation/device/device.dart';
import 'package:xcamera/src/ffi/library/library.dart';
import 'package:xcamera/src/ffi/struct/struct.dart';
import 'package:xcamera/src/implementation/exception/exception.dart';

import 'models/camera_description.dart';

export 'models/camera_description.dart';

/// Enumerates all available video capture devices on the system.
///
/// This function queries the system for available camera devices and returns
/// a list of [CameraDescription] objects that provide technical details
/// about each valid and initialized camera device.
Future<List<CameraDescription>> availableCameras() async {
  try {
    // Step 1: Allocate memory for device pointer array
    final Pointer<Pointer<Device>> devicesPointer = calloc<Pointer<Device>>();

    // Step 2: Check if devicesPointer allocation succeeded
    if (devicesPointer == nullptr) {
      throw MemoryAllocationException(
        message: 'Failed to allocate memory for device pointers',
      );
    }

    // Step 3: Allocate memory for device count pointer
    final Pointer<Int32> devicesCountPointer = calloc<Int32>();

    // Step 4: Check if devicesCountPointer allocation succeeded
    if (devicesCountPointer == nullptr) {
      // Free the previously allocated devicesPointer
      calloc.free(devicesPointer);

      throw MemoryAllocationException(
        message: 'Failed to allocate memory for device count pointer',
      );
    }

    // Step 5: List to hold valid and initialized camera devices
    final List<CameraDescription> cameras = <CameraDescription>[];

    try {
      // Step 6: Load the native camera library to access camera functions
      final DynamicLibrary library = await openNativeLibrary();

      try {
        // Step 7: Initialize controllers for interacting with native device functions
        final CameraDeviceController deviceController = CameraDeviceController.fromLibrary(library);
        final CameraDeviceEnumerator deviceEnumerator = CameraDeviceEnumerator.fromLibrary(library);

        try {
          // Step 8: Call native function to enumerate available camera devices
          final CameraDeviceEnumeratorStatus? enumeratorStatus = CameraDeviceEnumeratorStatusExtension.fromValue(
            deviceEnumerator.enumerateDevices(
              devicesPointer,
              devicesCountPointer,
            ),
          );

          // Step 9: Check if enumeration was successful, otherwise throw an error
          if (enumeratorStatus == null || enumeratorStatus != CameraDeviceEnumeratorStatus.success) {
            throw DeviceEnumerationException(
              message: '${enumeratorStatus?.message ?? 'Device enumeration failed'} (${enumeratorStatus?.name ?? 'unknown'})',
            );
          }

          // Step 10: Extract the list of devices and the count of devices found
          final (Pointer<Device> devices, int devicesCount) = (
            devicesPointer.value,
            devicesCountPointer.value,
          );

          // Step 11: Iterate through all devices found during enumeration
          for (int index = 0; index < devicesCount; index++) {
            // Access the device at the current index in the devices list
            final Device device = devices[index];

            // Step 12: Attempt to open the device and get its file descriptor
            final int fileDescriptor = deviceController.openDevice(device.node);

            // Step 13: Skip the device if it cannot be opened and continue with the next one
            if (fileDescriptor < 0) continue;

            try {
              // Step 14: Allocate memory for the capability struct of the device
              final Pointer<Capability> capabilitiesPointer = calloc<Capability>();

              // Step 15: Ensure memory allocation for capabilities struct succeeded
              if (capabilitiesPointer == nullptr) {
                throw MemoryAllocationException(
                  message: 'Failed to allocate memory for capabilities structure',
                );
              }

              try {
                // Step 16: Query the native device capabilities using the controller
                final CameraDeviceControllerStatus? controllerStatus = CameraDeviceControllerStatusExtension.fromValue(
                  deviceController.getCapabilities(
                    fileDescriptor,
                    capabilitiesPointer,
                  ),
                );

                // Step 17: Ensure capability query was successful
                if (controllerStatus == null || controllerStatus != CameraDeviceControllerStatus.success) {
                  throw CapabilityEnumerationException(
                    message: '${controllerStatus?.message ?? 'Failed to retrieve device capabilities'} (${controllerStatus?.name ?? 'unknown'})',
                  );
                }

                // Step 18: Extract the device capabilities from native memory
                final Capability capabilities = capabilitiesPointer.ref;

                // Step 19: Get the driver capabilities from the capabilities bitmask
                final Set<DeviceCapability> driverCapabilities = DeviceCapabilityExtension.fromBitmask(capabilities.capabilities);

                // Step 20: Check if the driver supports device capabilities
                if (driverCapabilities.contains(DeviceCapability.deviceCaps)) {
                  // Step 21: Get the actual device capabilities from the device capabilities bitmask
                  final Set<DeviceCapability> deviceCapabilities = DeviceCapabilityExtension.fromBitmask(capabilities.deviceCaps);

                  // Step 22: Check if the device supports video capture (single-plane or multi-plane formats)
                  if (deviceCapabilities.contains(DeviceCapability.videoCapture) || deviceCapabilities.contains(DeviceCapability.videoCaptureMPlane)) {
                    // Step 23: If the device is initialized, create a CameraDescription object for this device
                    if (device.isInitialized) {
                      cameras.add(
                        CameraDescription(
                          index: device.index,
                          node: device.node.toDartString(),
                          name: String.fromCharCodes(capabilities.card.elements.toList().where((char) => char != 0)),
                          driver: String.fromCharCodes(capabilities.driver.elements.toList().where((char) => char != 0)),
                          driverVersion: '${(capabilities.version >> 16) & 0xFF}.${(capabilities.version >> 8) & 0xFF}.${capabilities.version & 0xFF}',
                          driverCapabilityBitmask: capabilities.capabilities,
                          driverCapabilities: driverCapabilities,
                          deviceCapabilityBitmask: capabilities.deviceCaps,
                          deviceCapabilities: deviceCapabilities,
                          busInfo: String.fromCharCodes(capabilities.busInfo.elements.toList().where((char) => char != 0)),
                        ),
                      );
                    }
                  }
                }
              } catch (exception) {
                // Re-throw any exception encountered during capability fetch
                rethrow;
              } finally {
                // Step 24: Free memory allocated for the capabilities struct after usage
                calloc.free(capabilitiesPointer);
              }
            } catch (exception) {
              // Re-throw any exception encountered while processing the device
              rethrow;
            } finally {
              // Step 25: Close the device after processing regardless of the outcome
              deviceController.closeDevice(fileDescriptor);
            }
          }
        } catch (exception) {
          // Re-throw any exception encountered during device enumeration
          rethrow;
        } finally {
          // Step 26: Always release memory allocated during device enumeration
          deviceEnumerator.releaseDevices(devicesPointer, devicesCountPointer.value);
        }
      } catch (exception) {
        // Re-throw any exception encountered during the library loading or initialization
        rethrow;
      } finally {
        // Step 27: Close the dynamic library and perform cleanup
        library.close();
        await nativeLibraryCleanup();
      }
    } catch (exception) {
      // Re-throw any exceptions encountered during the whole process
      rethrow;
    } finally {
      // Step 28: Clean up by freeing all manually allocated memory
      if (devicesPointer != nullptr) calloc.free(devicesPointer);
      if (devicesCountPointer != nullptr) calloc.free(devicesCountPointer);
    }

    // Step 29: Return the final list of discovered and initialized camera devices
    return cameras;
  } catch (exception) {
    // Catch and re-throw any higher-level exceptions
    rethrow;
  }
}
