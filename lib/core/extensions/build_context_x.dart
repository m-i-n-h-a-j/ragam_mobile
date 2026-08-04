import 'package:flutter/material.dart';

/// Shorthands for the theme lookups that appear in nearly every widget.
extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get text => Theme.of(this).textTheme;

  MediaQueryData get media => MediaQuery.of(this);

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
