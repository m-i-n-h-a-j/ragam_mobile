import 'package:flutter/foundation.dart';

/// A folder on device that holds audio, as shown in library settings.
@immutable
class MusicFolder {
  const MusicFolder({
    required this.path,
    required this.trackCount,
    required this.sizeLabel,
    this.isSystemFolder = false,
  });

  /// Absolute path on device. Doubles as the identity of the folder.
  final String path;

  final int trackCount;

  /// Pre-formatted on-disk size, e.g. `1.2 GB`.
  final String sizeLabel;

  /// Ringtones, notifications, alarms and the like — audio that is almost
  /// never music, so it is excluded by default.
  final bool isSystemFolder;

  /// Last path segment, used as the display name.
  String get name {
    final int separator = path.lastIndexOf('/');
    if (separator == -1 || separator == path.length - 1) {
      return path;
    }
    return path.substring(separator + 1);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is MusicFolder && other.path == path);

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'MusicFolder($path, $trackCount tracks)';
}
