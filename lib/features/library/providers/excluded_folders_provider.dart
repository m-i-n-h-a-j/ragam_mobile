import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/static_folder_source.dart';
import '../models/music_folder.dart';

/// Folders available to include in or exclude from the library.
///
/// Static for now; becomes a scan of device storage later.
final Provider<List<MusicFolder>> musicFoldersProvider =
    Provider<List<MusicFolder>>(
      (Ref ref) => StaticFolderSource.load(),
      name: 'musicFolders',
    );

/// Folders Ragam suggests hiding — system alert sounds.
final Provider<Set<String>> recommendedExclusionsProvider =
    Provider<Set<String>>(
      (Ref ref) => StaticFolderSource.recommendedExclusions,
      name: 'recommendedExclusions',
    );

/// Selection restored from storage at startup.
///
/// Overridden in `main()` with what was persisted; the default keeps tests and
/// a fresh install on an empty selection.
final Provider<Set<String>> excludedFoldersSeedProvider = Provider<Set<String>>(
  (Ref ref) => const <String>{},
  name: 'excludedFoldersSeed',
);

/// Paths the user has chosen to keep out of the library.
final NotifierProvider<ExcludedFoldersNotifier, Set<String>>
excludedFoldersProvider =
    NotifierProvider<ExcludedFoldersNotifier, Set<String>>(
      ExcludedFoldersNotifier.new,
      name: 'excludedFolders',
    );

class ExcludedFoldersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.read(excludedFoldersSeedProvider);

  void toggle(String path) {
    final Set<String> next = Set<String>.of(state);
    if (!next.remove(path)) {
      next.add(path);
    }
    state = Set<String>.unmodifiable(next);
  }

  bool isExcluded(String path) => state.contains(path);

  /// Excludes Ragam's suggested set, leaving any other choice untouched.
  void applyRecommended() {
    state = Set<String>.unmodifiable(<String>{
      ...state,
      ...StaticFolderSource.recommendedExclusions,
    });
  }

  /// Undoes [applyRecommended] without touching folders the user picked.
  void removeRecommended() {
    state = Set<String>.unmodifiable(
      state.difference(StaticFolderSource.recommendedExclusions),
    );
  }

  void clear() => state = const <String>{};
}

/// How many tracks the current exclusions hide from the library.
final Provider<int> excludedTrackCountProvider = Provider<int>((Ref ref) {
  final Set<String> excluded = ref.watch(excludedFoldersProvider);
  return ref
      .watch(musicFoldersProvider)
      .where((MusicFolder folder) => excluded.contains(folder.path))
      .fold(0, (int sum, MusicFolder folder) => sum + folder.trackCount);
}, name: 'excludedTrackCount');
