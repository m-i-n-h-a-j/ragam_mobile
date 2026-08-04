import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../library/models/music_folder.dart';
import '../../../library/providers/excluded_folders_provider.dart';
import '../../models/onboarding_step.dart';
import '../../providers/onboarding_providers.dart';
import '../widgets/folder_exclusion_tile.dart';
import '../widgets/onboarding_scaffold.dart';

/// Step two: pick the folders to keep out of the library.
class ExcludedFoldersPage extends ConsumerStatefulWidget {
  const ExcludedFoldersPage({super.key});

  @override
  ConsumerState<ExcludedFoldersPage> createState() =>
      _ExcludedFoldersPageState();
}

class _ExcludedFoldersPageState extends ConsumerState<ExcludedFoldersPage> {
  bool _isFinishing = false;

  Future<void> _finish() async {
    setState(() => _isFinishing = true);

    try {
      await ref.read(onboardingCompleteProvider.notifier).complete();
      if (mounted) {
        context.go(AppRoutes.home);
      }
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() => _isFinishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save your folder choices.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<MusicFolder> folders = ref.watch(musicFoldersProvider);
    final Set<String> excluded = ref.watch(excludedFoldersProvider);
    final Set<String> recommended = ref.watch(recommendedExclusionsProvider);
    final ExcludedFoldersNotifier notifier = ref.read(
      excludedFoldersProvider.notifier,
    );

    return OnboardingScaffold(
      step: OnboardingStep.excludedFolders,
      title: 'Skip what is not music',
      subtitle:
          'Ringtones, voice notes and podcast downloads are audio too. Turn '
          'off any folder you would rather not see in your library.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: AppSpacing.pagePadding,
            child: Row(
              spacing: AppSpacing.sm,
              children: <Widget>[
                FilterChip(
                  label: const Text('Recommended'),
                  selected:
                      recommended.isNotEmpty &&
                      excluded.containsAll(recommended),
                  onSelected: (bool selected) => selected
                      ? notifier.applyRecommended()
                      : notifier.removeRecommended(),
                ),
                FilterChip(
                  label: const Text('Nothing excluded'),
                  selected: excluded.isEmpty,
                  onSelected: (bool selected) {
                    if (selected) {
                      notifier.clear();
                    }
                  },
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              itemCount: folders.length,
              itemBuilder: (BuildContext context, int index) {
                final MusicFolder folder = folders[index];
                return FolderExclusionTile(
                  folder: folder,
                  isExcluded: excluded.contains(folder.path),
                  onChanged: (_) => notifier.toggle(folder.path),
                );
              },
            ),
          ),
        ],
      ),
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: <Widget>[
          const _ExclusionSummary(),
          FilledButton(
            onPressed: _isFinishing ? null : _finish,
            child: _isFinishing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Finish'),
          ),
        ],
      ),
    );
  }
}

/// Live count of what the current selection hides.
class _ExclusionSummary extends ConsumerWidget {
  const _ExclusionSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int folderCount = ref.watch(excludedFoldersProvider).length;
    final int trackCount = ref.watch(excludedTrackCountProvider);

    final String message = folderCount == 0
        ? 'Every folder will be scanned.'
        : '$folderCount ${folderCount == 1 ? 'folder' : 'folders'} excluded · '
              '$trackCount tracks hidden';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
