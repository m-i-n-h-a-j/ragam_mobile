import 'package:flutter/material.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../models/onboarding_step.dart';

/// Segmented "step n of m" indicator for the welcome flow.
class OnboardingProgress extends StatelessWidget {
  const OnboardingProgress({required this.step, super.key});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Semantics(
      label: 'Step ${step.index1Based} of ${OnboardingStep.count}',
      child: Row(
        spacing: AppSpacing.sm,
        children: <Widget>[
          for (final OnboardingStep value in OnboardingStep.values)
            Expanded(
              child: AnimatedContainer(
                duration: AppMotion.standard,
                curve: AppMotion.standardCurve,
                height: AppSpacing.xs,
                decoration: BoxDecoration(
                  borderRadius: AppShapes.extraSmall,
                  color: value.index <= step.index
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
