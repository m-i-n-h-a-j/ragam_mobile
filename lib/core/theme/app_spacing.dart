import 'package:flutter/widgets.dart';

/// 4dp spacing grid, per the Material 3 layout guidance.
///
/// https://m3.material.io/foundations/layout/understanding-layout/spacing
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Compact-window body margin.
  static const double pageMargin = lg;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageMargin,
  );

  static const SizedBox gapXs = SizedBox(height: xs, width: xs);
  static const SizedBox gapSm = SizedBox(height: sm, width: sm);
  static const SizedBox gapMd = SizedBox(height: md, width: md);
  static const SizedBox gapLg = SizedBox(height: lg, width: lg);
  static const SizedBox gapXl = SizedBox(height: xl, width: xl);
  static const SizedBox gapXxl = SizedBox(height: xxl, width: xxl);
}
