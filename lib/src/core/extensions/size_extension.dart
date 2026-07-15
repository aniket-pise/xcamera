// lib/src/core/extensions/size_extension.dart

import 'dart:ui';

extension SizeExtensions on Size {
  int get area => (width * height).toInt();
}
