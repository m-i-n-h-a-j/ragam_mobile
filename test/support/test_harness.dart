import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ragam_mobile/app/router/app_router.dart';
import 'package:ragam_mobile/core/theme/app_theme.dart';
import 'package:ragam_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:ragam_mobile/features/permissions/data/audio_permission_service.dart';
import 'package:ragam_mobile/features/permissions/models/audio_permission_status.dart';

/// Scriptable stand-in for the platform permission plumbing.
class FakeAudioPermissionService implements AudioPermissionService {
  FakeAudioPermissionService({
    this.status = AudioPermissionStatus.denied,
    this.statusAfterRequest,
  });

  /// Current status. Mutable so a test can simulate the user changing it in
  /// system settings while the app is backgrounded.
  AudioPermissionStatus status;

  /// What [request] resolves to. Defaults to leaving [status] untouched.
  AudioPermissionStatus? statusAfterRequest;

  int requestCount = 0;
  int openSettingsCount = 0;

  @override
  Future<AudioPermissionStatus> check() async => status;

  @override
  Future<AudioPermissionStatus> request() async {
    requestCount++;
    return status = statusAfterRequest ?? status;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCount++;
    return true;
  }
}

/// In-memory stand-in for the `shared_preferences`-backed repository.
class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({this.complete = false});

  bool complete;
  Set<String> excludedFolders = <String>{};

  /// Set to make the writes fail, exercising the error path.
  bool throwOnWrite = false;

  @override
  Future<bool> isComplete() async => complete;

  @override
  Future<void> markComplete() async {
    if (throwOnWrite) {
      throw const FormatException('storage unavailable');
    }
    complete = true;
  }

  @override
  Future<Set<String>> readExcludedFolders() async => excludedFolders;

  @override
  Future<void> writeExcludedFolders(Set<String> paths) async {
    if (throwOnWrite) {
      throw const FormatException('storage unavailable');
    }
    excludedFolders = paths;
  }

  @override
  Future<void> reset() async {
    complete = false;
    excludedFolders = <String>{};
  }
}

/// Boots the real router and theme against [container].
///
/// [RagamApp] is deliberately not used: its `DynamicColorBuilder` reaches for
/// a platform plugin that does not exist under `flutter_test`.
Future<void> pumpRagam(
  WidgetTester tester, {
  required ProviderContainer container,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const _TestApp()),
  );
  await tester.pumpAndSettle();
}

class _TestApp extends ConsumerWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
