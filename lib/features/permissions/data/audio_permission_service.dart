import 'package:permission_handler/permission_handler.dart';

import '../models/audio_permission_status.dart';

/// Wraps the platform permission plumbing so the rest of the app never imports
/// `permission_handler`, and so tests can swap in a fake.
abstract interface class AudioPermissionService {
  /// Current status, without prompting.
  Future<AudioPermissionStatus> check();

  /// Shows the system prompt, if the platform will still show it.
  Future<AudioPermissionStatus> request();

  /// Opens the OS settings page for this app.
  ///
  /// Returns whether the settings screen was actually opened.
  Future<bool> openSettings();
}

class PlatformAudioPermissionService implements AudioPermissionService {
  const PlatformAudioPermissionService();

  /// `Permission.audio` maps to `READ_MEDIA_AUDIO` on Android 13+ and falls
  /// back to `READ_EXTERNAL_STORAGE` below it.
  static const Permission _permission = Permission.audio;

  @override
  Future<AudioPermissionStatus> check() async {
    return AudioPermissionStatus.fromPlatform(await _permission.status);
  }

  @override
  Future<AudioPermissionStatus> request() async {
    return AudioPermissionStatus.fromPlatform(await _permission.request());
  }

  @override
  Future<bool> openSettings() => openAppSettings();
}
