import 'package:flutter/material.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../models/onboarding_step.dart';
import 'onboarding_progress.dart';

/// Shared chrome for the welcome flow: step indicator, headline block, a
/// scrolling body, and a pinned action bar.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.actions,
    super.key,
  });

  final OnboardingStep step;
  final String title;
  final String subtitle;

  /// Fills the space between the headline and the action bar.
  final Widget body;

  /// Pinned to the bottom, above the system gesture inset.
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = context.text;
    final ColorScheme colors = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  OnboardingProgress(step: step),
                  AppSpacing.gapXl,
                  Text(title, style: text.headlineMedium),
                  AppSpacing.gapSm,
                  Text(
                    subtitle,
                    style: text.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.lg,
              ),
              child: actions,
            ),
          ],
        ),
      ),
    );
  }
}
