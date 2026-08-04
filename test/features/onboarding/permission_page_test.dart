import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ragam_mobile/features/permissions/models/audio_permission_status.dart';
import 'package:ragam_mobile/features/permissions/providers/audio_permission_provider.dart';

import '../../support/test_harness.dart';

void main() {
  ProviderContainer containerFor(FakeAudioPermissionService service) {
    return ProviderContainer.test(
      overrides: [audioPermissionServiceProvider.overrideWithValue(service)],
    );
  }

  testWidgets('a fresh install lands on the permission step', (
    WidgetTester tester,
  ) async {
    final service = FakeAudioPermissionService();
    await pumpRagam(tester, container: containerFor(service));

    expect(find.text('Let Ragam find your music'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Allow access'), findsOneWidget);
  });

  testWidgets('granting shows the success card and a way forward', (
    WidgetTester tester,
  ) async {
    final service = FakeAudioPermissionService(
      statusAfterRequest: AudioPermissionStatus.granted,
    );
    await pumpRagam(tester, container: containerFor(service));

    await tester.tap(find.widgetWithText(FilledButton, 'Allow access'));
    await tester.pumpAndSettle();

    expect(service.requestCount, 1);
    expect(find.textContaining('Access granted'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Continue'), findsOneWidget);
    // Nothing left to opt out of once access is granted.
    expect(find.widgetWithText(TextButton, 'Not now'), findsNothing);
  });

  testWidgets('a blocked permission sends the user to system settings', (
    WidgetTester tester,
  ) async {
    final service = FakeAudioPermissionService(
      status: AudioPermissionStatus.blocked,
    );
    await pumpRagam(tester, container: containerFor(service));

    expect(find.textContaining('blocked in system settings'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Open settings'));
    await tester.pumpAndSettle();

    expect(service.openSettingsCount, 1);
    // A blocked permission cannot be re-prompted, so we must not have tried.
    expect(service.requestCount, 0);
  });

  testWidgets('"Continue" moves on to the folder step', (
    WidgetTester tester,
  ) async {
    final service = FakeAudioPermissionService(
      status: AudioPermissionStatus.granted,
    );
    await pumpRagam(tester, container: containerFor(service));

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Skip what is not music'), findsOneWidget);
  });

  testWidgets('"Not now" moves on without granting', (
    WidgetTester tester,
  ) async {
    final service = FakeAudioPermissionService();
    await pumpRagam(tester, container: containerFor(service));

    await tester.tap(find.widgetWithText(TextButton, 'Not now'));
    await tester.pumpAndSettle();

    expect(find.text('Skip what is not music'), findsOneWidget);
    expect(service.requestCount, 0);
  });
}
