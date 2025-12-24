// File Path: xcamera/test/helpers/fake_path_provider.dart

import 'dart:io';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'test_helpers.dart';

/// Test implementation of PathProviderPlatform that creates managed temporary
/// directories. All created directories are tracked in TestConfig.tempDirs
/// for automatic cleanup after tests complete.
///
/// This prevents the need for actual file system access and ensures test
/// isolation by using temporary directories.
class FakePathProvider extends PathProviderPlatform {
  /// Overrides the default temporary path provider to:
  /// 1. Create a uniquely named temporary directory
  /// 2. Track the directory for automatic cleanup
  /// 3. Return the directory path for plugin file operations
  ///
  /// Returns: String path to the created temporary directory
  /// Side-effect: Adds created directory to TestConfig.tempDirs for cleanup
  @override
  Future<String?> getTemporaryPath() async {
    // Create a uniquely named temporary directory for test isolation
    final dir = Directory.systemTemp.createTempSync('xcamera_test_');

    // Track directory for automatic cleanup during test teardown
    TestConfig.tempDirs.add(dir);

    // Return the directory path for use in camera file operations
    return dir.path;
  }
}
