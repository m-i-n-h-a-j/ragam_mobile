import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../permissions/models/audio_permission_status.dart';
import '../../../permissions/providers/audio_permission_provider.dart';
import '../../models/onboarding_step.dart';
import '../widgets/onboarding_scaffold.dart';
import '../widgets/permission_detail_tile.dart';
import '../widgets/permission_status_card.dart';

/// Step one: ask for read access to on-device audio.
class PermissionPage extends ConsumerWidget {
  const PermissionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AudioPermissionStatus> permission = ref.watch(
      audioPermissionProvider,
    );
    final AudioPermissionStatus status =
        permission.value ?? AudioPermissionStatus.unknown;

    ref.listen<AsyncValue<AudioPermissionStatus>>(audioPermissionProvider, (
      AsyncValue<AudioPermissionStatus>? previous,
      AsyncValue<AudioPermissionStatus> next,
    ) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't check the audio permission.")),
        );
      }
    });

    return OnboardingScaffold(
      step: OnboardingStep.permission,
      title: 'Let Ragam find your music',
      subtitle:
          'Ragam plays what is already on this device. It needs permission to '
          'read your audio files to build the library.',
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: <Widget>[
          // Status sits above the fold: after a denial the reason has to be
          // visible without scrolling.
          PermissionStatusCard(status: status),
          if (status != AudioPermissionStatus.denied &&
              status != AudioPermissionStatus.unknown)
            AppSpacing.gapLg,
          const _PermissionHero(),
          AppSpacing.gapXl,
          const Card(
            child: Column(
              children: <Widget>[
                AppSpacing.gapSm,
                PermissionDetailTile(
                  icon: Icons.graphic_eq_rounded,
                  title: 'Reads your audio files',
                  description:
                      'Track metadata, artwork and folder names, so albums '
                      'and artists come out right.',
                ),
                Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                PermissionDetailTile(
                  icon: Icons.cloud_off_rounded,
                  title: 'Nothing leaves the device',
                  description:
                      'No uploads, no accounts, no analytics on your library.',
                ),
                Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                PermissionDetailTile(
                  icon: Icons.tune_rounded,
                  title: 'You choose what is included',
                  description:
                      'Exclude any folder in the next step, and change it '
                      'later in settings.',
                ),
                AppSpacing.gapSm,
              ],
            ),
          ),
        ],
      ),
      actions: _PermissionActions(status: status, isBusy: permission.isLoading),
    );
  }
}

class _PermissionHero extends StatelessWidget {
  const _PermissionHero();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return Container(
      height: 168,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: AppShapes.extraLarge,
      ),
      alignment: Alignment.center,
      child: Icon(Icons.library_music_rounded, size: 72, color: colors.primary),
    );
  }
}

class _PermissionActions extends ConsumerWidget {
  const _PermissionActions({required this.status, required this.isBusy});

  final AudioPermissionStatus status;
  final bool isBusy;

  Future<void> _onPrimaryPressed(BuildContext context, WidgetRef ref) async {
    switch (status) {
      case AudioPermissionStatus.granted:
        context.go(AppRoutes.onboardingFolders);
      case AudioPermissionStatus.blocked:
        await ref.read(audioPermissionProvider.notifier).openSettings();
      case AudioPermissionStatus.denied:
      case AudioPermissionStatus.unknown:
        await ref.read(audioPermissionProvider.notifier).request();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Android reports `denied` for a permission that has never been asked
    // about, so denied and unknown share the first-run wording.
    final String label = switch (status) {
      AudioPermissionStatus.granted => 'Continue',
      AudioPermissionStatus.blocked => 'Open settings',
      AudioPermissionStatus.denied ||
      AudioPermissionStatus.unknown => 'Allow access',
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: <Widget>[
        FilledButton(
          onPressed: isBusy ? null : () => _onPrimaryPressed(context, ref),
          child: isBusy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label),
        ),
        if (!status.isGranted)
          TextButton(
            onPressed: isBusy
                ? null
                : () => context.go(AppRoutes.onboardingFolders),
            child: const Text('Not now'),
          ),
      ],
    );
  }
}
