import 'package:flutter/material.dart';

import '../../../../core/extensions/build_context_x.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../library/models/music_folder.dart';

/// One folder row. The switch reads as "hide this folder", so on means
/// excluded.
class FolderExclusionTile extends StatelessWidget {
  const FolderExclusionTile({
    required this.folder,
    required this.isExcluded,
    required this.onChanged,
    super.key,
  });

  final MusicFolder folder;
  final bool isExcluded;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final TextTheme text = context.text;

    return AnimatedOpacity(
      duration: AppMotion.quick,
      curve: AppMotion.standardCurve,
      opacity: isExcluded ? 0.6 : 1,
      child: SwitchListTile(
        value: isExcluded,
        onChanged: onChanged,
        secondary: CircleAvatar(
          backgroundColor: isExcluded
              ? colors.surfaceContainerHighest
              : colors.primaryContainer,
          foregroundColor: isExcluded
              ? colors.onSurfaceVariant
              : colors.onPrimaryContainer,
          child: Icon(
            folder.isSystemFolder
                ? Icons.notifications_rounded
                : Icons.folder_rounded,
          ),
        ),
        title: Text(
          folder.name,
          style: text.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppSpacing.gapXs,
            Text(
              folder.path,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${folder.trackCount} tracks · ${folder.sizeLabel}',
              style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        isThreeLine: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
      ),
    );
  }
}
