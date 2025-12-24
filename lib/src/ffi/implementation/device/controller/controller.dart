// File Path: xcamera/lib/src/ffi/implementation/device/controller/controller.dart

import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:xcamera/src/ffi/struct/struct.dart';

export 'enum/status.dart';

/// Native function signature for opening a device
///
/// This function opens the device node at the specified path.
///
/// Parameters:
///   - [deviceNode] - A null-terminated UTF-8 string representing the device path (e.g., `/dev/video0`).
///
/// Returns:
///   - The file descriptor (non-negative integer) on success.
///   - Non-zero error status code (negative integer) on failure.
///
/// Memory:
///   - The FFI will handle the memory for the input string, so the caller does not need to manage it.
typedef OpenDeviceNative = Int32 Function(Pointer<Utf8> deviceNode);

/// Dart-compatible wrapper for `OpenDeviceNative`.
///
/// This function opens the camera device at the given device path.
///
/// Parameters:
///   - [deviceNode] - A pointer to a null-terminated UTF-8 string representing the device path.
///
/// Returns:
///   - The file descriptor (non-negative integer) on success.
///   - A non-zero error status code (negative integer) on failure.
///
/// Memory:
///   - The caller must ensure that the memory for [deviceNode] is properly managed, as it is allocated from the FFI.
typedef OpenDeviceDart = int Function(Pointer<Utf8> deviceNode);

/// Native function signature for closing a device
///
/// This function closes the device associated with the given file descriptor.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor returned by `open` to close the device.
///
/// Returns:
///   - `0` on success.
///   - Non-zero error status code on failure.
///
/// Memory:
///   - The caller does not need to manage memory for the file descriptor, as it will be automatically cleaned up by the OS.
typedef CloseDeviceNative = Int32 Function(Int32 fileDescriptor);

/// Dart-compatible wrapper for `CloseDeviceNative`.
///
/// This function closes the camera device associated with the provided file descriptor.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the device to close.
///
/// Returns:
///   - `0` on success.
///   - Non-zero status code on failure (usually a negative error code).
typedef CloseDeviceDart = int Function(int fileDescriptor);

/// Native function signature for querying device capabilities
///
/// This function queries the capabilities of the camera device associated with the given file descriptor.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the opened device.
///   - [capability]     - A pointer to a `Capability` struct that will be populated with the device's capabilities.
///
/// Returns:
///   - `0` on success.
///   - Non-zero error status code (from `XCamera::Device::Controller::Status`) on failure.
///
/// Memory:
///   - The caller must allocate and manage memory for the `capability` struct before calling this function.
typedef GetCapabilitiesNative = Int32 Function(Int32 fileDescriptor, Pointer<Capability> capability);

/// Dart-compatible wrapper for `GetCapabilitiesNative`.
///
/// This function queries the capabilities of the camera device and populates the provided `Capability` struct.
///
/// Parameters:
///   - [fileDescriptor] - The file descriptor of the opened device.
///   - [capability]     - A pointer to the `Capability` struct where the device's capabilities will be stored.
///
/// Returns:
///   - `0` on success.
///   - Non-zero error status code on failure.
///
/// Memory:
///   - The caller must ensure the `capability` struct is allocated before calling this function.
typedef GetCapabilitiesDart = int Function(int fileDescriptor, Pointer<Capability> capability);

/// FFI controller for low-level camera device operations.
///
/// This class exposes native C/C++ functions for controlling camera devices, including:
/// - Opening camera devices
/// - Closing camera devices
/// - Querying device capabilities
///
/// All methods are direct bindings to corresponding native functions.
/// These functions are intended to be used with dynamically loaded V4L2-compatible libraries.
///
/// All methods in this class manage device operations, including opening and closing devices,
/// and querying their capabilities, making it easy to integrate camera control into Dart applications.
class CameraDeviceController {
  /// Native function to open a camera device.
  ///
  /// This method opens the device node at the specified path and returns a file descriptor
  /// to interact with the device.
  ///
  /// Parameters:
  ///   - [deviceNode] - A pointer to a null-terminated UTF-8 string representing the device path (e.g., `/dev/video0`).
  ///
  /// Returns:
  ///   - The file descriptor (non-negative integer) on success.
  ///   - A non-zero error status code (negative integer) on failure.
  ///
  /// Memory:
  ///   - The caller must ensure proper memory management for the [deviceNode] string.
  final OpenDeviceDart openDevice;

  /// Native function to close a camera device.
  ///
  /// This method closes the camera device associated with the provided file descriptor.
  ///
  /// Parameters:
  ///   - [fileDescriptor] - The file descriptor of the device to be closed.
  ///
  /// Returns:
  ///   - `0` on success.
  ///   - Non-zero error status code on failure.
  final CloseDeviceDart closeDevice;

  /// Native function to query device capabilities.
  ///
  /// This method retrieves the capabilities of the camera device and stores them in the provided struct.
  ///
  /// Parameters:
  ///   - [fileDescriptor] - The file descriptor of the opened device.
  ///   - [capability]     - A pointer to the `Capability` struct that will be populated with the device's capabilities.
  ///
  /// Returns:
  ///   - `0` on success.
  ///   - Non-zero error status code indicating failure.
  ///
  /// Memory:
  ///   - The caller must ensure the `capability` struct is allocated before calling this function.
  final GetCapabilitiesDart getCapabilities;

  /// Private constructor for dependency injection.
  ///
  /// This constructor is used to instantiate the `CameraDeviceController` class with the necessary
  /// native functions to interact with the camera device.
  CameraDeviceController._({required this.openDevice, required this.closeDevice, required this.getCapabilities});

  /// Factory constructor to create a configured `CameraDeviceController` instance.
  ///
  /// This constructor binds the Dart functions to the corresponding native C/C++ functions
  /// in the dynamic library, allowing the use of native camera functions in Dart.
  ///
  /// Parameters:
  ///   - [library] - The [DynamicLibrary] instance that contains the native camera functions.
  ///
  /// Returns:
  ///   - A configured [CameraDeviceController] instance ready for use.
  factory CameraDeviceController.fromLibrary(DynamicLibrary library) {
    return CameraDeviceController._(
      openDevice: library.lookupFunction<OpenDeviceNative, OpenDeviceDart>('xcamera_device_controller_open'),
      closeDevice: library.lookupFunction<CloseDeviceNative, CloseDeviceDart>('xcamera_device_controller_close'),
      getCapabilities: library.lookupFunction<GetCapabilitiesNative, GetCapabilitiesDart>('xcamera_device_controller_get_capabilities'),
    );
  }
}
