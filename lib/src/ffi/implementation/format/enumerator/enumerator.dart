// File Path: xcamera/lib/src/ffi/implementation/format/enumerator/enumerator.dart

import 'dart:ffi';

import 'package:xcamera/src/ffi/struct/struct.dart';

export 'enum/status.dart';

/// Native function signature for enumerating frame intervals
///
/// This function is used to enumerate all supported frame intervals (frame rates)
/// for a given pixel format and resolution. It will populate the provided pointer
/// with the list of frame intervals and store the total count of intervals in
/// the provided count pointer.
///
/// Parameters:
///   - [fileDescriptor]       - The file descriptor of the video device.
///   - [pixelFormat]          - The FourCC pixel format of the video device.
///   - [width]                - The frame width in pixels.
///   - [height]               - The frame height in pixels.
///   - [frameIntervals]       - A double pointer that will be populated with an array of frame intervals.
///   - [frameIntervalsLength] - A pointer to store the number of frame intervals found.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
///
/// Memory:
///   - The caller must ensure that the memory for [frameIntervals] is properly managed.
///   - The array of frame intervals must be released using the `releaseFrameIntervals` function.
typedef EnumerateFrameIntervalsNative = Int32 Function(Int32 fileDescriptor, Uint32 pixelFormat, Uint32 width, Uint32 height, Pointer<Pointer<FrameIntervalEnum>> frameIntervals, Pointer<Int32> frameIntervalsLength);

/// Dart-compatible wrapper for `EnumerateFrameIntervalsNative`.
///
/// This function calls the native C function to enumerate all supported frame intervals
/// for a given pixel format and resolution, and it populates the provided pointers with the
/// list of frame intervals and the count of intervals found.
///
/// Parameters:
///   - [fileDescriptor]       - The file descriptor of the video device.
///   - [pixelFormat]          - The FourCC pixel format of the video device.
///   - [width]                - The frame width in pixels.
///   - [height]               - The frame height in pixels.
///   - [frameIntervals]       - Output pointer to an array of frame intervals, which will be populated.
///   - [frameIntervalsLength] - Output pointer to the length of the frame intervals array.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef EnumerateFrameIntervalsDart = int Function(int fileDescriptor, int pixelFormat, int width, int height, Pointer<Pointer<FrameIntervalEnum>> frameIntervals, Pointer<Int32> frameIntervalsLength);

/// Native function signature for enumerating frame sizes
///
/// This function is used to enumerate all supported frame sizes for a given pixel
/// format. It will populate the provided pointer with the list of frame sizes and
/// store the total count of sizes in the provided count pointer.
///
/// Parameters:
///   - [fileDescriptor]   - The file descriptor of the video device.
///   - [pixelFormat]      - The FourCC pixel format of the video device.
///   - [frameSizes]       - A double pointer that will be populated with an array of frame sizes.
///   - [frameSizesLength] - A pointer to store the number of frame sizes found.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
///
/// Memory:
///   - The caller must ensure that the memory for [frameSizes] is properly managed.
///   - The array of frame sizes must be released using the `releaseFrameSizes` function.
typedef EnumerateFrameSizesNative = Int32 Function(Int32 fileDescriptor, Uint32 pixelFormat, Pointer<Pointer<FrameSizeEnum>> frameSizes, Pointer<Int32> frameSizesLength);

/// Dart-compatible wrapper for `EnumerateFrameSizesNative`.
///
/// This function calls the native C function to enumerate all supported frame sizes
/// for a given pixel format and populates the provided pointers with the list of frame sizes
/// and the count of sizes found.
///
/// Parameters:
///   - [fileDescriptor]   - The file descriptor of the video device.
///   - [pixelFormat]      - The FourCC pixel format of the video device.
///   - [frameSizes]       - Output pointer to an array of frame sizes, which will be populated.
///   - [frameSizesLength] - Output pointer to the length of the frame sizes array.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef EnumerateFrameSizesDart = int Function(int fileDescriptor, int pixelFormat, Pointer<Pointer<FrameSizeEnum>> frameSizes, Pointer<Int32> frameSizesLength);

/// Native function signature for enumerating format descriptors
///
/// This function is used to enumerate all supported pixel format descriptors for
/// the given device. It will populate the provided pointer with the list of format
/// descriptors and store the total count of descriptors in the provided count pointer.
///
/// Parameters:
///   - [fileDescriptor]          - The file descriptor of the video device.
///   - [deviceCapabilities]      - The capabilities flags of the video device.
///   - [formatDescriptors]       - A double pointer that will be populated with an array of format descriptors.
///   - [formatDescriptorsLength] - A pointer to store the number of format descriptors found.
///
/// Returns:
///   - A status code, where 0 indicates success and non-zero indicates failure.
///
/// Memory:
///   - The caller must ensure that the memory for [formatDescriptors] is properly managed.
///   - The array of format descriptors must be released using the `releaseFormatDescriptors` function.
typedef EnumerateFormatDescriptorsNative = Int32 Function(Int32 fileDescriptor, Uint32 deviceCapabilities, Pointer<Pointer<FormatDescriptor>> formatDescriptors, Pointer<Int32> formatDescriptorsLength);

/// Dart-compatible wrapper for `EnumerateFormatDescriptorsNative`.
///
/// This function calls the native C function to enumerate all supported pixel format descriptors
/// for the given device and populates the provided pointers with the list of format descriptors
/// and the count of descriptors found.
///
/// Parameters:
///   - [fileDescriptor]          - The file descriptor of the video device.
///   - [deviceCapabilities]      - The capabilities flags of the video device.
///   - [formatDescriptors]       - Output pointer to an array of format descriptors, which will be populated.
///   - [formatDescriptorsLength] - Output pointer to the length of the format descriptors array.
///
/// Returns:
///   - 0 on success, non-zero on failure.
typedef EnumerateFormatDescriptorsDart = int Function(int fileDescriptor, int deviceCapabilities, Pointer<Pointer<FormatDescriptor>> formatDescriptors, Pointer<Int32> formatDescriptorsLength);

/// Native function signature for releasing frame intervals memory
///
/// This function is used to release memory allocated by `xcamera_format_enumerate_frame_intervals()`.
/// It should be called when the frame intervals array is no longer needed to prevent memory leaks.
///
/// Parameters:
///   - [frameIntervals] - Pointer to the frame intervals array to be released
///
/// Memory:
///   - This function will free all memory associated with the frame intervals array
///   - The pointer becomes invalid after this call and should not be used
typedef ReleaseFrameIntervalsNative = Void Function(Pointer<FrameIntervalEnum> frameIntervals);

/// Dart-compatible wrapper for `ReleaseFrameIntervalsNative`
///
/// This provides a Dart-friendly interface to the native memory release function.
/// It handles the conversion between Dart and C types automatically.
typedef ReleaseFrameIntervalsDart = void Function(Pointer<FrameIntervalEnum> frameIntervals);

/// Native function signature for releasing frame sizes memory
///
/// This function is used to release memory allocated by `xcamera_format_enumerate_frame_sizes()`.
/// It should be called when the frame sizes array is no longer needed to prevent memory leaks.
///
/// Parameters:
///   - [frameSizes] - Pointer to the frame sizes array to be released
///
/// Memory:
///   - This function will free all memory associated with the frame sizes array
///   - The pointer becomes invalid after this call and should not be used
typedef ReleaseFrameSizesNative = Void Function(Pointer<FrameSizeEnum> frameSizes);

/// Dart-compatible wrapper for `ReleaseFrameSizesNative`
///
/// This provides a Dart-friendly interface to the native memory release function.
/// It handles the conversion between Dart and C types automatically.
typedef ReleaseFrameSizesDart = void Function(Pointer<FrameSizeEnum> frameSizes);

/// Native function signature for releasing format descriptors memory
///
/// This function is used to release memory allocated by `xcamera_format_enumerate_format_descriptors()`.
/// It should be called when the format descriptors array is no longer needed to prevent memory leaks.
///
/// Parameters:
///   - [formatDescriptors] - Pointer to the format descriptors array to be released
///
/// Memory:
///   - This function will free all memory associated with the format descriptors array
///   - The pointer becomes invalid after this call and should not be used
typedef ReleaseFormatDescriptorsNative = Void Function(Pointer<FormatDescriptor> formatDescriptors);

/// Dart-compatible wrapper for `ReleaseFormatDescriptorsNative`
///
/// This provides a Dart-friendly interface to the native memory release function.
/// It handles the conversion between Dart and C types automatically.
typedef ReleaseFormatDescriptorsDart = void Function(Pointer<FormatDescriptor> formatDescriptors);

/// FFI enumerator class for discovering camera format-related information.
///
/// This class exposes native C/C++ functions for:
/// - Enumerating frame intervals, frame sizes, and pixel format descriptors
/// - Managing memory for allocated format-related data structures
///
/// It acts as a bridge between Dart code and V4L2-compatible C/C++ libraries,
/// providing complete lifecycle management for camera format discovery.
///
/// Key Functionalities:
/// - Enumeration:
///   - Frame intervals for specific pixel formats and resolutions
///   - Frame sizes for specific pixel formats
///   - Pixel format descriptors for the device
/// - Memory Management:
///   - Proper release of allocated frame intervals
///   - Proper release of allocated frame sizes
///   - Proper release of allocated format descriptors
///
/// Usage Notes:
/// - All methods are direct bindings to native functions
/// - Intended for use with dynamically loaded V4L2-compatible libraries
/// - Callers must pair enumeration calls with corresponding release calls
/// - Memory release should occur after processing the enumerated data
///
/// Memory Safety:
/// - Each enumerate method allocates native memory that must be released
/// - Corresponding release methods are provided for each data type
/// - Failure to release memory will result in leaks
class CameraFormatEnumerator {
  /// Native function to enumerate frame intervals.
  ///
  /// This method calls the native function to enumerate supported frame intervals
  /// for a given pixel format and resolution. It populates the provided `frameIntervals`
  /// pointer with an array of frame intervals and stores the total count in the `frameIntervalsLength` pointer.
  ///
  /// Parameters:
  ///   - [fileDescriptor]       - The file descriptor of the video device.
  ///   - [pixelFormat]          - The FourCC pixel format of the video device.
  ///   - [width]                - The frame width in pixels.
  ///   - [height]               - The frame height in pixels.
  ///   - [frameIntervals]       - A pointer to store the array of frame intervals.
  ///   - [frameIntervalsLength] - A pointer to store the number of frame intervals found.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final EnumerateFrameIntervalsDart enumerateFrameIntervals;

  /// Native function to enumerate frame sizes.
  ///
  /// This method calls the native function to enumerate supported frame sizes
  /// for a given pixel format and populates the provided `frameSizes` pointer with an array
  /// of frame sizes and the `frameSizesLength` pointer with the number of frame sizes found.
  ///
  /// Parameters:
  ///   - [fileDescriptor]       - The file descriptor of the video device.
  ///   - [pixelFormat]          - The FourCC pixel format of the video device.
  ///   - [frameSizes]           - A pointer to store the array of frame sizes.
  ///   - [frameSizesLength]     - A pointer to store the number of frame sizes found.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final EnumerateFrameSizesDart enumerateFrameSizes;

  /// Native function to enumerate format descriptors.
  ///
  /// This method calls the native function to enumerate supported pixel format descriptors
  /// for the given video device and populates the provided `formatDescriptors` pointer with an array
  /// of format descriptors and the `formatDescriptorsLength` pointer with the number of format descriptors found.
  ///
  /// Parameters:
  ///   - [fileDescriptor]          - The file descriptor of the video device.
  ///   - [deviceCapabilities]      - The capabilities flags of the video device.
  ///   - [formatDescriptors]       - A pointer to store the array of format descriptors.
  ///   - [formatDescriptorsLength] - A pointer to store the number of format descriptors found.
  ///
  /// Returns:
  ///   - 0 on success, non-zero on failure.
  final EnumerateFormatDescriptorsDart enumerateFormatDescriptors;

  /// Native function to release frame intervals memory
  ///
  /// This method calls the native function to release memory allocated for frame intervals.
  /// It should be called when the frame intervals data is no longer needed.
  ///
  /// Parameters:
  ///   - [frameIntervals] - Pointer to the frame intervals array to release
  ///
  /// Memory:
  ///   - After calling this method, the pointer becomes invalid
  ///   - Calling this method multiple times with the same pointer may cause crashes
  final ReleaseFrameIntervalsDart releaseFrameIntervals;

  /// Native function to release frame sizes memory
  ///
  /// This method calls the native function to release memory allocated for frame sizes.
  /// It should be called when the frame sizes data is no longer needed.
  ///
  /// Parameters:
  ///   - [frameSizes] - Pointer to the frame sizes array to release
  ///
  /// Memory:
  ///   - After calling this method, the pointer becomes invalid
  ///   - Calling this method multiple times with the same pointer may cause crashes
  final ReleaseFrameSizesDart releaseFrameSizes;

  /// Native function to release format descriptors memory
  ///
  /// This method calls the native function to release memory allocated for format descriptors.
  /// It should be called when the format descriptors data is no longer needed.
  ///
  /// Parameters:
  ///   - [formatDescriptors] - Pointer to the format descriptors array to release
  ///
  /// Memory:
  ///   - After calling this method, the pointer becomes invalid
  ///   - Calling this method multiple times with the same pointer may cause crashes
  final ReleaseFormatDescriptorsDart releaseFormatDescriptors;

  /// Private constructor for dependency injection.
  ///
  /// This constructor is used to instantiate the `CameraFormatEnumerator` class
  /// with the provided functions for:
  /// - Enumerating frame intervals, frame sizes, and format descriptors
  /// - Releasing memory for allocated frame intervals, frame sizes, and format descriptors
  ///
  /// Parameters:
  ///   - [enumerateFrameIntervals] - Function to enumerate supported frame intervals
  ///   - [enumerateFrameSizes] - Function to enumerate supported frame sizes
  ///   - [enumerateFormatDescriptors] - Function to enumerate supported format descriptors
  ///   - [releaseFrameIntervals] - Function to release memory for frame intervals
  ///   - [releaseFrameSizes] - Function to release memory for frame sizes
  ///   - [releaseFormatDescriptors] - Function to release memory for format descriptors
  ///
  /// Usage:
  ///   - Should only be used internally by the factory constructor
  ///   - All parameters are required to ensure complete functionality
  CameraFormatEnumerator._({required this.enumerateFrameIntervals, required this.enumerateFrameSizes, required this.enumerateFormatDescriptors, required this.releaseFrameIntervals, required this.releaseFrameSizes, required this.releaseFormatDescriptors});

  /// Factory constructor to create a configured `CameraFormatEnumerator` instance.
  ///
  /// This method binds the Dart functions to their corresponding native C/C++
  /// functions in the dynamic library.
  ///
  /// Parameters:
  ///   - [library] - The [DynamicLibrary] instance containing the native camera functions.
  ///
  /// Returns:
  ///   - A configured [CameraFormatEnumerator] ready for use.
  factory CameraFormatEnumerator.fromLibrary(DynamicLibrary library) {
    return CameraFormatEnumerator._(
      enumerateFrameIntervals: library.lookupFunction<EnumerateFrameIntervalsNative, EnumerateFrameIntervalsDart>('xcamera_format_enumerate_frame_intervals'),
      enumerateFrameSizes: library.lookupFunction<EnumerateFrameSizesNative, EnumerateFrameSizesDart>('xcamera_format_enumerate_frame_sizes'),
      enumerateFormatDescriptors: library.lookupFunction<EnumerateFormatDescriptorsNative, EnumerateFormatDescriptorsDart>('xcamera_format_enumerate_format_descriptors'),
      releaseFrameIntervals: library.lookupFunction<ReleaseFrameIntervalsNative, ReleaseFrameIntervalsDart>('xcamera_format_release_frame_intervals'),
      releaseFrameSizes: library.lookupFunction<ReleaseFrameSizesNative, ReleaseFrameSizesDart>('xcamera_format_release_frame_sizes'),
      releaseFormatDescriptors: library.lookupFunction<ReleaseFormatDescriptorsNative, ReleaseFormatDescriptorsDart>('xcamera_format_release_format_descriptors'),
    );
  }
}
