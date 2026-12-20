import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class SeedMotion {
  static const double pressScale = 0.95;
  static const Duration pressDown = Duration(milliseconds: 150);
  static const Duration pressRelease = Duration(milliseconds: 150);
  static const Cubic pressCurve = Cubic(0, 0, 0.15, 1);
  static const Cubic releaseCurve = Cubic(0, 0, 0.15, 1);

  static const double scaleDepth = 2;
  static const double widthDivisor = 4;
  static const double minBasis = 24;

  static const Duration d1 = Duration(milliseconds: 50);
  static const Duration d2 = Duration(milliseconds: 100);
  static const Duration d3 = Duration(milliseconds: 150);
  static const Duration d4 = Duration(milliseconds: 200);
  static const Duration d5 = Duration(milliseconds: 250);
  static const Duration d6 = Duration(milliseconds: 300);
  static const Duration colorTransition = d3;

  static const Duration sheetEnter = d6;
  static const Duration sheetExit = d4;
  static const Duration backdropEnter = d6;
  static const Duration backdropExit = d4;

  static const Cubic linear = Cubic(0, 0, 1, 1);
  static const Cubic easing = Cubic(0.35, 0, 0.35, 1);
  static const Cubic enter = Cubic(0, 0, 0.15, 1);
  static const Cubic exit = Cubic(0.35, 0, 1, 1);
  static const Cubic enterExpressive = Cubic(0.03, 0.4, 0.1, 1);
  static const Cubic exitExpressive = Cubic(0.35, 0, 0.95, 0.55);

  static const double legacyScale95 = 0.95;
  static const double legacyScale97 = 0.97;
  static const double legacyScale98 = 0.98;

  static double scaleForSize(Size size) {
    final double width = size.width.isFinite ? size.width : 0;
    final double height = size.height.isFinite ? size.height : 0;
    final double basis =
        math.max(height, math.max(width / widthDivisor, minBasis));
    return (basis - scaleDepth) / basis;
  }

  static double scaleForDimensions(
      {required double width, required double height}) {
    return scaleForSize(Size(width, height));
  }
}
