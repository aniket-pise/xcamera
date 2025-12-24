// File Path: xcamera/lib/src/ffi/struct/types/fraction.dart

import 'dart:ffi';

/// Represents a fractional value (numerator/denominator).
///
/// This structure is used to represent fractional values, commonly employed in scenarios such as
/// frame intervals (e.g., 30/1 for 30 FPS, or 1/1000 for 1 millisecond). It stores a numerator and a
/// denominator, which can be used in calculations or comparisons involving fractional values.
/// This is frequently used in V4L2 for expressing timing information such as frame rates.
///
/// Example: A frame interval of 1/30 would represent a frame rate of 30 frames per second.
final class Fraction extends Struct {
  /// Numerator of the fraction.
  ///
  /// The numerator is the top part of the fraction (e.g., for 30/1, the numerator is 30).
  @Uint32()
  external int numerator;

  /// Denominator of the fraction.
  ///
  /// The denominator is the bottom part of the fraction (e.g., for 30/1, the denominator is 1).
  @Uint32()
  external int denominator;
}
