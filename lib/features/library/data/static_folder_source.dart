import '../models/music_folder.dart';

/// Placeholder folder listing.
///
/// Mirrors a typical Android storage layout so the onboarding UI can be built
/// and tested before the real MediaStore scan exists. Replace the body of
/// [load] with the scanner — nothing else needs to change.
abstract final class StaticFolderSource {
  static const List<MusicFolder> folders = <MusicFolder>[
    MusicFolder(
      path: '/storage/emulated/0/Music',
      trackCount: 842,
      sizeLabel: '6.1 GB',
    ),
    MusicFolder(
      path: '/storage/emulated/0/Music/Hi-Res',
      trackCount: 126,
      sizeLabel: '9.4 GB',
    ),
    MusicFolder(
      path: '/storage/emulated/0/Download',
      trackCount: 73,
      sizeLabel: '512 MB',
    ),
    MusicFolder(
      path: '/storage/emulated/0/Podcasts',
      trackCount: 41,
      sizeLabel: '1.8 GB',
    ),
    MusicFolder(
      path: '/storage/emulated/0/Recordings',
      trackCount: 18,
      sizeLabel: '96 MB',
    ),
    MusicFolder(
      path: '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio',
      trackCount: 214,
      sizeLabel: '287 MB',
    ),
    MusicFolder(
      path: '/storage/emulated/0/Ringtones',
      trackCount: 27,
      sizeLabel: '34 MB',
      isSystemFolder: true,
    ),
    MusicFolder(
      path: '/storage/emulated/0/Notifications',
      trackCount: 52,
      sizeLabel: '11 MB',
      isSystemFolder: true,
    ),
    MusicFolder(
      path: '/storage/emulated/0/Alarms',
      trackCount: 14,
      sizeLabel: '8 MB',
      isSystemFolder: true,
    ),
  ];

  static List<MusicFolder> load() => folders;

  /// Folders Ragam suggests hiding: system alert sounds, which are audio files
  /// but never music.
  static Set<String> get recommendedExclusions => folders
      .where((MusicFolder folder) => folder.isSystemFolder)
      .map((MusicFolder folder) => folder.path)
      .toSet();
}
