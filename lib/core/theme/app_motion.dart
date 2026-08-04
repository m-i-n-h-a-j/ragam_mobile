import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Motion tokens, aliased onto the framework's Material 3 [Durations] and
/// [Easing] so every animation in the app pulls from the same scale.
///
/// https://m3.material.io/styles/motion/easing-and-duration/tokens-specs
abstract final class AppMotion {
  /// Selection state flips, ripples settling.
  static const Duration quick = Durations.short4;

  /// Cards and list rows reacting to a tap.
  static const Duration standard = Durations.medium2;

  /// Entering or leaving surfaces.
  static const Duration emphasized = Durations.long2;

  static const Curve standardCurve = Easing.standard;
  static const Curve enterCurve = Easing.emphasizedDecelerate;
  static const Curve exitCurve = Easing.emphasizedAccelerate;

  /// Android uses the predictive-back shared-element transition, which falls
  /// back to [FadeForwardsPageTransitionsBuilder] (the current Material 3
  /// default) below Android U and on programmatic navigation.
  static const PageTransitionsTheme pageTransitions = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
    },
  );
}
