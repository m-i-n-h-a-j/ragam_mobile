import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ragam_mobile/app/router/app_router.dart';
import 'package:ragam_mobile/app/router/routes.dart';
import 'package:ragam_mobile/features/library/data/static_folder_source.dart';
import 'package:ragam_mobile/features/library/providers/excluded_folders_provider.dart';
import 'package:ragam_mobile/features/onboarding/providers/onboarding_providers.dart';
import 'package:ragam_mobile/features/permissions/models/audio_permission_status.dart';
import 'package:ragam_mobile/features/permissions/providers/audio_permission_provider.dart';

import '../../support/test_harness.dart';

void main() {
  /// Boots straight onto step two with the permission already granted.
  Future<ProviderContainer> pumpFolderStep(
    WidgetTester tester, {
    FakeOnboardingRepository? repository,
  }) async {
    final ProviderContainer container = ProviderContainer.test(
      overrides: [
        audioPermissionServiceProvider.overrideWithValue(
          FakeAudioPermissionService(status: AudioPermissionStatus.granted),
        ),
        if (repository != null)
          onboardingRepositoryProvider.overrideWithValue(repository),
      ],
    );

    await pumpRagam(tester, container: container);
    container.read(appRouterProvider).go(AppRoutes.onboardingFolders);
    await tester.pumpAndSettle();

    return container;
  }

  testWidgets('every static folder is listed', (WidgetTester tester) async {
    await pumpFolderStep(tester);

    expect(find.text('Skip what is not music'), findsOneWidget);
    expect(find.text('Every folder will be scanned.'), findsOneWidget);

    final Finder list = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    for (final folder in StaticFolderSource.folders) {
      await tester.scrollUntilVisible(
        find.text(folder.name),
        200,
        scrollable: list,
      );
      expect(
        find.text(folder.name),
        findsOneWidget,
        reason: 'missing a row for ${folder.path}',
      );
    }
  });

  testWidgets('toggling a row excludes that folder', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpFolderStep(tester);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(container.read(excludedFoldersProvider), <String>{
      StaticFolderSource.folders.first.path,
    });
    expect(find.textContaining('1 folder excluded'), findsOneWidget);
  });

  testWidgets('the Recommended chip excludes the system folders', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpFolderStep(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'Recommended'));
    await tester.pumpAndSettle();

    expect(
      container.read(excludedFoldersProvider),
      StaticFolderSource.recommendedExclusions,
    );
    expect(
      find.textContaining(
        '${StaticFolderSource.recommendedExclusions.length} folders excluded',
      ),
      findsOneWidget,
    );
  });

  testWidgets('"Nothing excluded" clears the selection', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpFolderStep(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'Recommended'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Nothing excluded'));
    await tester.pumpAndSettle();

    expect(container.read(excludedFoldersProvider), isEmpty);
  });

  testWidgets('"Finish" persists the selection and opens the library', (
    WidgetTester tester,
  ) async {
    final repository = FakeOnboardingRepository();
    await pumpFolderStep(tester, repository: repository);

    await tester.tap(find.widgetWithText(FilterChip, 'Recommended'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Finish'));
    await tester.pumpAndSettle();

    expect(repository.complete, isTrue);
    expect(
      repository.excludedFolders,
      StaticFolderSource.recommendedExclusions,
    );
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('a failed save keeps the user on the folder step', (
    WidgetTester tester,
  ) async {
    final repository = FakeOnboardingRepository()..throwOnWrite = true;
    await pumpFolderStep(tester, repository: repository);

    await tester.tap(find.widgetWithText(FilledButton, 'Finish'));
    await tester.pumpAndSettle();

    expect(repository.complete, isFalse);
    expect(find.text('Skip what is not music'), findsOneWidget);
    expect(find.text("Couldn't save your folder choices."), findsOneWidget);
  });
}
