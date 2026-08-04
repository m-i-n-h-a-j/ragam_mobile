import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ragam_mobile/features/library/data/static_folder_source.dart';
import 'package:ragam_mobile/features/library/providers/excluded_folders_provider.dart';

void main() {
  group('ExcludedFoldersNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer.test();
    });

    test('starts from the seeded selection', () {
      final ProviderContainer seeded = ProviderContainer.test(
        overrides: [
          excludedFoldersSeedProvider.overrideWithValue(<String>{'/a', '/b'}),
        ],
      );

      expect(seeded.read(excludedFoldersProvider), <String>{'/a', '/b'});
    });

    test('starts empty with no seed', () {
      expect(container.read(excludedFoldersProvider), isEmpty);
    });

    test('toggle adds then removes a path', () {
      final ExcludedFoldersNotifier notifier = container.read(
        excludedFoldersProvider.notifier,
      );

      notifier.toggle('/storage/emulated/0/Ringtones');
      expect(
        container.read(excludedFoldersProvider),
        contains('/storage/emulated/0/Ringtones'),
      );

      notifier.toggle('/storage/emulated/0/Ringtones');
      expect(container.read(excludedFoldersProvider), isEmpty);
    });

    test('applyRecommended excludes every system folder', () {
      container.read(excludedFoldersProvider.notifier).applyRecommended();

      expect(
        container.read(excludedFoldersProvider),
        StaticFolderSource.recommendedExclusions,
      );
      expect(
        StaticFolderSource.recommendedExclusions,
        isNotEmpty,
        reason: 'the recommended preset should not be a no-op',
      );
    });

    test('applyRecommended keeps choices the user already made', () {
      final ExcludedFoldersNotifier notifier = container.read(
        excludedFoldersProvider.notifier,
      );

      notifier.toggle('/storage/emulated/0/Download');
      notifier.applyRecommended();

      expect(
        container.read(excludedFoldersProvider),
        containsAll(<String>{
          '/storage/emulated/0/Download',
          ...StaticFolderSource.recommendedExclusions,
        }),
      );
    });

    test('removeRecommended keeps the user\'s own picks', () {
      final ExcludedFoldersNotifier notifier = container.read(
        excludedFoldersProvider.notifier,
      );

      notifier.toggle('/storage/emulated/0/Download');
      notifier.applyRecommended();
      notifier.removeRecommended();

      expect(container.read(excludedFoldersProvider), <String>{
        '/storage/emulated/0/Download',
      });
    });

    test('clear drops everything', () {
      final ExcludedFoldersNotifier notifier = container.read(
        excludedFoldersProvider.notifier,
      );

      notifier.applyRecommended();
      notifier.clear();

      expect(container.read(excludedFoldersProvider), isEmpty);
    });
  });

  test('excludedTrackCountProvider sums the excluded folders', () {
    final ProviderContainer container = ProviderContainer.test();
    final int expected = StaticFolderSource.folders
        .where((folder) => folder.isSystemFolder)
        .fold(0, (int sum, folder) => sum + folder.trackCount);

    expect(container.read(excludedTrackCountProvider), 0);

    container.read(excludedFoldersProvider.notifier).applyRecommended();

    expect(container.read(excludedTrackCountProvider), expected);
  });
}
