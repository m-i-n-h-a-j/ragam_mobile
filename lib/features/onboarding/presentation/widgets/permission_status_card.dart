import 'package:flutter/material.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../permissions/models/audio_permission_status.dart';

/// Feedback banner shown once the permission has been decided.
///
/// Collapses while the answer is still unknown or merely denied — at that
/// point the call-to-action button alone carries the message.
class PermissionStatusCard extends StatelessWidget {
  const PermissionStatusCard({required this.status, super.key});

  final AudioPermissionStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme text = context.text;

    final _StatusPresentation? presentation = switch (status) {
      AudioPermissionStatus.granted => _StatusPresentation(
        icon: Icons.check_circle_rounded,
        message: 'Access granted. Ragam can read the audio on this device.',
        container: colors.secondaryContainer,
        onContainer: colors.onSecondaryContainer,
      ),
      AudioPermissionStatus.blocked => _StatusPresentation(
        icon: Icons.lock_rounded,
        message:
            'Access is blocked in system settings. Turn on Music and audio '
            'for Ragam to build your library.',
        container: colors.errorContainer,
        onContainer: colors.onErrorContainer,
      ),
      AudioPermissionStatus.denied || AudioPermissionStatus.unknown => null,
    };

    if (presentation == null) {
      return const SizedBox.shrink();
    }

    return Card.filled(
      color: presentation.container,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: <Widget>[
            Icon(presentation.icon, color: presentation.onContainer),
            Expanded(
              child: Text(
                presentation.message,
                style: text.bodyMedium?.copyWith(
                  color: presentation.onContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPresentation {
  const _StatusPresentation({
    required this.icon,
    required this.message,
    required this.container,
    required this.onContainer,
  });

  final IconData icon;
  final String message;
  final Color container;
  final Color onContainer;
}
