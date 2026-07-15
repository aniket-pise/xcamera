// test/core/errors/camera_exception_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/core/errors/camera_exception.dart';

void main() {
  group('CameraException Subclasses', () {
    test('CameraEnumerationException toString matches format', () {
      const exception = CameraEnumerationException('Failed to list devices');
      expect(exception.message, 'Failed to list devices');
      expect(exception.toString(), 'CameraEnumerationException: Failed to list devices');
    });

    test('CameraPermissionException toString matches format', () {
      const exception = CameraPermissionException('Missing camera permissions');
      expect(exception.message, 'Missing camera permissions');
      expect(exception.toString(), 'CameraPermissionException: Missing camera permissions');
    });

    test('CameraUnknownException toString matches format', () {
      const exception = CameraUnknownException('An unknown error occurred');
      expect(exception.message, 'An unknown error occurred');
      expect(exception.toString(), 'CameraUnknownException: An unknown error occurred');
    });
  });
}
