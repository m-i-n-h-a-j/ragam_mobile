import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/audio_permission_service.dart';
import '../models/audio_permission_status.dart';

final Provider<AudioPermissionService> audioPermissionServiceProvider =
    Provider<AudioPermissionService>(
      (Ref ref) => const PlatformAudioPermissionService(),
      name: 'audioPermissionService',
    );

/// Tracks whether Ragam may read audio off local storage.
final AsyncNotifierProvider<AudioPermissionNotifier, AudioPermissionStatus>
audioPermissionProvider =
    AsyncNotifierProvider<AudioPermissionNotifier, AudioPermissionStatus>(
      AudioPermissionNotifier.new,
      name: 'audioPermission',
    );

class AudioPermissionNotifier extends AsyncNotifier<AudioPermissionStatus> {
  AppLifecycleListener? _lifecycleListener;

  @override
  Future<AudioPermissionStatus> build() async {
    // The user can flip this permission in system settings while we are
    // backgrounded, so re-read it whenever the app comes back to the front.
    _lifecycleListener = AppLifecycleListener(onResume: refresh);
    ref.onDispose(() {
      _lifecycleListener?.dispose();
      _lifecycleListener = null;
    });

    return ref.read(audioPermissionServiceProvider).check();
  }

  /// Re-reads the status without prompting.
  Future<void> refresh() async {
    final AudioPermissionService service = ref.read(
      audioPermissionServiceProvider,
    );
    state = await AsyncValue.guard(service.check);
  }

  /// Shows the system prompt.
  ///
  /// A blocked permission cannot be re-prompted, so this becomes a plain
  /// refresh in that case and the UI sends the user to settings instead.
  Future<void> request() async {
    final AudioPermissionService service = ref.read(
      audioPermissionServiceProvider,
    );

    if (state.value?.isBlocked ?? false) {
      return refresh();
    }

    state = const AsyncValue<AudioPermissionStatus>.loading();
    state = await AsyncValue.guard(service.request);
  }

  /// Sends the user to the OS settings page for Ragam.
  Future<bool> openSettings() {
    return ref.read(audioPermissionServiceProvider).openSettings();
  }
}
