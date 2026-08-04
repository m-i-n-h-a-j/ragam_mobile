import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/shared_preferences_provider.dart';
import '../../library/providers/excluded_folders_provider.dart';
import '../data/onboarding_repository.dart';

final Provider<OnboardingRepository> onboardingRepositoryProvider =
    Provider<OnboardingRepository>(
      (Ref ref) => OnboardingRepository(ref.watch(sharedPreferencesProvider)),
      name: 'onboardingRepository',
    );

/// Whether onboarding was already finished, as read from storage at startup.
///
/// Overridden in `main()`. Keeping it a plain synchronous value is what lets
/// the router redirect decide the first route without a loading frame.
final Provider<bool> onboardingCompleteSeedProvider = Provider<bool>(
  (Ref ref) => false,
  name: 'onboardingCompleteSeed',
);

/// Live completion flag. The router reads this on every redirect.
final NotifierProvider<OnboardingStatusNotifier, bool>
onboardingCompleteProvider = NotifierProvider<OnboardingStatusNotifier, bool>(
  OnboardingStatusNotifier.new,
  name: 'onboardingComplete',
);

class OnboardingStatusNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(onboardingCompleteSeedProvider);

  /// Persists the user's folder choices and marks the flow done.
  ///
  /// State flips only after the write succeeds, so a storage failure leaves
  /// the user in onboarding rather than dropping their choices silently.
  Future<void> complete() async {
    final OnboardingRepository repository = ref.read(
      onboardingRepositoryProvider,
    );

    await repository.writeExcludedFolders(ref.read(excludedFoldersProvider));
    await repository.markComplete();

    state = true;
  }

  /// Sends the user back through the welcome flow.
  Future<void> reset() async {
    await ref.read(onboardingRepositoryProvider).reset();
    state = false;
  }
}
