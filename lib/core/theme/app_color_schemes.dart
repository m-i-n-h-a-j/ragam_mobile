import 'package:flutter/material.dart';

/// Brand seed. Every tonal palette in the app is derived from this single
/// colour, so changing it re-themes the whole product.
const Color kRagamSeed = Color(0xFF1DB954);

/// Which Material 3 tonal-palette algorithm to derive from [kRagamSeed].
///
/// `vibrant` keeps chroma high across the palette, which suits album art and
/// waveform accents. `expressive` (hue-shifted) and `tonalSpot` (the Material
/// default, pastel/low chroma) are drop-in alternatives.
const DynamicSchemeVariant kRagamSchemeVariant = DynamicSchemeVariant.vibrant;

/// Seeded fallback schemes, used whenever the platform does not hand us a
/// wallpaper-derived palette.
abstract final class AppColorSchemes {
  static final ColorScheme light = ColorScheme.fromSeed(
    seedColor: kRagamSeed,
    dynamicSchemeVariant: kRagamSchemeVariant,
  );

  static final ColorScheme dark = ColorScheme.fromSeed(
    seedColor: kRagamSeed,
    brightness: Brightness.dark,
    dynamicSchemeVariant: kRagamSchemeVariant,
  );
}
