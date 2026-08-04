import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/storage_keys.dart';

/// Persists what the welcome flow decided.
class OnboardingRepository {
  const OnboardingRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  Future<bool> isComplete() async {
    return await _prefs.getBool(StorageKeys.onboardingComplete) ?? false;
  }

  Future<void> markComplete() {
    return _prefs.setBool(StorageKeys.onboardingComplete, true);
  }

  Future<Set<String>> readExcludedFolders() async {
    final List<String>? stored = await _prefs.getStringList(
      StorageKeys.excludedFolders,
    );
    return stored?.toSet() ?? const <String>{};
  }

  Future<void> writeExcludedFolders(Set<String> paths) {
    return _prefs.setStringList(
      StorageKeys.excludedFolders,
      paths.toList(growable: false),
    );
  }

  /// Clears the flow's state. Useful for a "replay onboarding" debug action.
  Future<void> reset() async {
    await _prefs.remove(StorageKeys.onboardingComplete);
    await _prefs.remove(StorageKeys.excludedFolders);
  }
}
