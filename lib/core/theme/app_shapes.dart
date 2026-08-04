import 'package:flutter/material.dart';

/// Material 3 shape scale.
///
/// https://m3.material.io/styles/shape/shape-scale-tokens
abstract final class AppRadius {
  static const double none = 0;
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 28;
}

/// Ready-made [BorderRadius] values off the shape scale.
abstract final class AppShapes {
  static const BorderRadius extraSmall = BorderRadius.all(
    Radius.circular(AppRadius.extraSmall),
  );
  static const BorderRadius small = BorderRadius.all(
    Radius.circular(AppRadius.small),
  );
  static const BorderRadius medium = BorderRadius.all(
    Radius.circular(AppRadius.medium),
  );
  static const BorderRadius large = BorderRadius.all(
    Radius.circular(AppRadius.large),
  );
  static const BorderRadius extraLarge = BorderRadius.all(
    Radius.circular(AppRadius.extraLarge),
  );

  static const RoundedRectangleBorder cardBorder = RoundedRectangleBorder(
    borderRadius: large,
  );
  static const RoundedRectangleBorder sheetBorder = RoundedRectangleBorder(
    borderRadius: extraLarge,
  );
  static const StadiumBorder pillBorder = StadiumBorder();
}
