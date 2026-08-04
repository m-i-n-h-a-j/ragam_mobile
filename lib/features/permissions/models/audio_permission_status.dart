import 'package:permission_handler/permission_handler.dart';

/// App-level view of the audio-read permission.
///
/// Collapses `permission_handler`'s platform-specific cases into the three
/// outcomes the UI actually branches on, plus an initial unknown state.
enum AudioPermissionStatus {
  /// Not checked yet.
  unknown,

  /// Ragam may read audio files.
  granted,

  /// Refused, but the system will still show the prompt again.
  denied,

  /// Refused for good — only the system settings screen can undo it.
  blocked;

  bool get isGranted => this == AudioPermissionStatus.granted;

  /// Whether the user can be re-prompted in-app, or must be sent to settings.
  bool get isBlocked => this == AudioPermissionStatus.blocked;

  static AudioPermissionStatus fromPlatform(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted ||
      // iOS may hand back partial access; a partial library still lets us
      // build something, so treat it as granted rather than dead-ending.
      PermissionStatus.limited ||
      PermissionStatus.provisional => AudioPermissionStatus.granted,
      // `restricted` is a parental-controls/MDM lock the user cannot lift from
      // our UI either, so it lands with the permanently-denied case.
      PermissionStatus.permanentlyDenied ||
      PermissionStatus.restricted => AudioPermissionStatus.blocked,
      PermissionStatus.denied => AudioPermissionStatus.denied,
    };
  }
}
