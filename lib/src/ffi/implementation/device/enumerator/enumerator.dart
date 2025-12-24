// File Path: xcamera/lib/src/ffi/implementation/device/enumerator/enumerator.dart

import 'dart:ffi';
import 'struct/device.dart';

export 'enum/status.dart';
export 'struct/device.dart';

/// Native function signature for device enumeration
///
/// This function is used to enumerate available video devices on the system.
/// It will populate the provided pointer with the list of devices and
/// store the total count of devices in the provided count pointer.
///
/// Parameters:
///   - [devices] - A double pointer that will be populated with an array of device objects.
///   - [count]   - A pointer to an integer where the number of devices found will be stored.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
///     Refer to the `XCamera::Device::Enumerator::Status` enumeration for possible status codes.
///
/// Memory:
///   - The caller must ensure that the memory for [devices] is properly managed.
///   - The array of devices must be released using the `releaseDevices` function.
typedef EnumerateDevicesNative = Int32 Function(Pointer<Pointer<Device>> devices, Pointer<Int32> count);

/// Dart-compatible wrapper for `EnumerateDevicesNative`.
///
/// This function calls the native C function to enumerate available video devices.
/// It populates the provided pointers with the list of devices and the count of devices found.
///
/// Parameters:
///   - [devices] - A pointer to a pointer, which will be populated with the array of available devices.
///   - [count]   - A pointer to store the number of devices found.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef EnumerateDevicesDart = int Function(Pointer<Pointer<Device>> devices, Pointer<Int32> count);

/// Native function signature for releasing memory allocated during device enumeration.
///
/// This function releases the memory previously allocated for the array of devices
/// returned by the `EnumerateDevicesNative` function.
///
/// Parameters:
///   - [devices] - A double pointer to the device array that needs to be released.
///   - [count]   - The number of devices in the array.
///
/// Memory:
///   - After calling this function, the [devices] pointer will be set to `null`
///     and the allocated memory will be freed.
typedef ReleaseDevicesNative = Void Function(Pointer<Pointer<Device>> devices, Int32 count);

/// Dart-compatible wrapper for `ReleaseDevicesNative`.
///
/// This function releases the memory allocated for the array of devices during enumeration.
/// It will set the devices pointer to null after releasing the memory.
///
/// Parameters:
///    - [devices] - The pointer to the device array that should be freed.
///    - [count]   - The number of devices in the array to be released.
///
/// Memory:
///   - After calling this function, the [devices] pointer will be null,
///     and the memory associated with the devices array will be deallocated.
typedef ReleaseDevicesDart = void Function(Pointer<Pointer<Device>> devices, int count);

/// FFI enumerator class for discovering available camera devices.
///
/// This class exposes native C/C++ functions for enumerating video devices and
/// managing memory related to device enumeration. It acts as a bridge between
/// Dart code and the V4L2-compatible C/C++ libraries.
///
/// It provides two main functionalities:
/// - Enumerating available video devices.
/// - Releasing memory allocated during device enumeration.
///
/// All methods in this class are direct bindings to the corresponding native
/// functions, and the class is intended for use with dynamically loaded
/// V4L2-compatible libraries.
class CameraDeviceEnumerator {
  /// Native function to enumerate devices.
  ///
  /// This method calls the native function to enumerate available video devices.
  /// It populates the provided `devices` pointer with an array of devices
  /// and stores the total number of devices in the `count` pointer.
  ///
  /// Parameters:
  ///   - [devices] - A pointer to a pointer, which will be populated with the array of available devices.
  ///   - [count]   - A pointer to an integer where the number of devices found will be stored.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure. Refer to `XCamera::Device::Enumerator::Status` for status codes.
  ///
  /// Memory:
  ///   - The caller must ensure that the memory for [devices] is properly managed.
  ///   - The array of devices must be released using the `releaseDevices` function.
  final EnumerateDevicesDart enumerateDevices;

  /// Native function to release device memory.
  ///
  /// This method releases the memory allocated for the array of devices
  /// during the enumeration process, ensuring that all allocated resources
  /// are properly cleaned up.
  ///
  /// Parameters:
  ///   - [devices] - A pointer to the device array that should be freed.
  ///   - [count]   - The number of devices in the array to be released.
  ///
  /// Memory:
  ///   - After calling this function, the [devices] pointer will be null,
  ///     and the memory associated with the devices array will be deallocated.
  final ReleaseDevicesDart releaseDevices;

  /// Private constructor for dependency injection.
  ///
  /// This constructor is used to instantiate the `CameraDeviceEnumerator` class
  /// with the provided functions for enumerating and releasing devices.
  CameraDeviceEnumerator._({required this.enumerateDevices, required this.releaseDevices});

  /// Factory constructor to create a configured `CameraDeviceEnumerator` instance.
  ///
  /// This method binds the Dart functions to their corresponding native C/C++
  /// functions in the dynamic library.
  ///
  /// Parameters:
  ///   - [library] - The [DynamicLibrary] instance containing the native camera functions.
  ///
  /// Returns:
  ///   - A configured [CameraDeviceEnumerator] ready for use.
  factory CameraDeviceEnumerator.fromLibrary(DynamicLibrary library) {
    return CameraDeviceEnumerator._(
      enumerateDevices: library.lookupFunction<EnumerateDevicesNative, EnumerateDevicesDart>('xcamera_device_enumerator_enumerate_devices'),
      releaseDevices: library.lookupFunction<ReleaseDevicesNative, ReleaseDevicesDart>('xcamera_device_enumerator_release_devices'),
    );
  }
}
