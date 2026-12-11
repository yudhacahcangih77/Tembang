class Song {
  final int id;
  final String title;
  final String artist;
  final String audioPath;
  final String? coverAssetPath;
  final String? lyricPath;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioPath,
    this.coverAssetPath,
    this.lyricPath,
  });
}