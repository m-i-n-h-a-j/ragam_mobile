import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_color_schemes.dart';
import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

class RagamApp extends ConsumerWidget {
  const RagamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        // `harmonized()` nudges the wallpaper palette toward our brand hue so
        // error/success colours stay recognisable across devices.
        final ColorScheme light =
            lightDynamic?.harmonized() ?? AppColorSchemes.light;
        final ColorScheme dark =
            darkDynamic?.harmonized() ?? AppColorSchemes.dark;

        return MaterialApp.router(
          title: 'Ragam',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(light),
          darkTheme: AppTheme.dark(dark),
          themeMode: ThemeMode.dark,
          routerConfig: router,
        );
      },
    );
  }
}
