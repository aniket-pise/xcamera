// File: xcamera/lib/src/ffi/library/library.dart

import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

/// Loads the native xcamera shared library (.so file) on Linux.
///
/// This function checks the temporary directory for the library. If it's not
/// found, it loads the library from assets, writes it to the temporary directory,
/// and ensures it's executable. It then returns a [DynamicLibrary] instance to
/// access the library's functions.
///
/// Parameters:
///   - [assetPath]: The path to the library in the assets.
///                  Defaults to `assets/library/libxcamera.so`.
///
/// Throws:
///   - [UnsupportedError] if the platform is not Linux.
///
/// Returns:
///   - A [DynamicLibrary] instance for interacting with the native library.
Future<DynamicLibrary> openNativeLibrary({String assetPath = 'assets/library/libxcamera.so'}) async {
  if (!Platform.isLinux) {
    throw UnsupportedError('Only Linux is supported by this plugin.');
  }

  // Get the path to the temporary directory where the native library
  // will be stored.
  final String temporaryDirectoryPath = (await getTemporaryDirectory()).path;

  // Extract the filename from the provided asset path (e.g., 'libxcamera.so').
  final String filename = basename(assetPath);

  // Create a File instance that points to the temporary location
  // for the native library.
  final File temporaryFile = File(join(temporaryDirectoryPath, filename));

  // If the library doesn't already exist in the temporary directory, load it
  // from assets.
  if (!(await temporaryFile.exists())) {
    // Load the library bytes from the asset bundle.
    final ByteData data = await rootBundle.load(join('packages/xcamera', assetPath));

    // Convert the loaded ByteData into a list of bytes.
    final Uint8List bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    // Write the bytes to the temporary file in the device's temp directory.
    await temporaryFile.writeAsBytes(bytes);

    // Set the file to be executable by running a chmod command.
    await Process.run('chmod', ['+x', temporaryFile.path]);
  }

  // Open and return the native dynamic library from the temporary file location.
  return DynamicLibrary.open(temporaryFile.path);
}

/// Cleans up the temporary native library file after use.
///
/// This function deletes the native library from the temporary directory,
/// ensuring there are no leftover files once they are no longer needed.
///
/// Parameters:
///   - [assetPath]: The path to the library file in the assets directory.
///                  Defaults to `assets/library/libxcamera.so`.
///
/// Returns:
///   - A [Future] that completes once the temporary file is deleted.
Future<void> nativeLibraryCleanup({String assetPath = 'assets/library/libxcamera.so'}) async {
  // Get the path to the temporary directory where the library is stored.
  final String temporaryDirectoryPath = (await getTemporaryDirectory()).path;

  // Extract the filename from the provided asset path (e.g., 'libxcamera.so').
  final String filename = basename(assetPath);

  // Create a File instance that points to the temporary location of
  // the native library.
  final File temporaryFile = File(join(temporaryDirectoryPath, filename));

  // If the temporary library file exists, delete it.
  if (await temporaryFile.exists()) {
    await temporaryFile.delete();
  }
}
