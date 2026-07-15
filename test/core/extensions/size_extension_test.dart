// test/core/extensions/size_extension_test.dart

import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/core/extensions/size_extension.dart';

void main() {
  group('SizeExtensions', () {
    test('area calculates width * height correctly', () {
      const size1 = Size(640, 480);
      expect(size1.area, 307200);

      const size2 = Size(1920, 1080);
      expect(size2.area, 2073600);

      const sizeZero = Size(0, 0);
      expect(sizeZero.area, 0);
    });
  });
}
