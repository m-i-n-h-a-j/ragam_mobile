import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's key-value store.
///
/// [SharedPreferencesAsync] talks to the platform on every call, so there is
/// no instance to await at startup and no stale in-memory cache to reconcile.
final Provider<SharedPreferencesAsync> sharedPreferencesProvider =
    Provider<SharedPreferencesAsync>(
      (Ref ref) => SharedPreferencesAsync(),
      name: 'sharedPreferences',
    );
