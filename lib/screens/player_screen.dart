import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/song_controller.dart';
import '../models/song_model.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  int _selectedTab = 0; // 0: Cover, 1: Lirik
  String _lyrics = "";
  bool _loadingLyrics = false;
  int? _currentSongId; // untuk melacak perubahan lagu

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadLyricsIfNeeded();
  }

  Future<void> _loadLyricsIfNeeded() async {
    final controller = context.read<SongController>();
    final song = controller.currentSong;
    if (song == null) return;

    // Reset lirik jika lagu berubah
    if (_currentSongId != song.id) {
      setState(() {
        _lyrics = "";
        _currentSongId = song.id;
      });
    }

    if (_selectedTab == 1 && _lyrics.isEmpty && !_loadingLyrics) {
      setState(() => _loadingLyrics = true);
      final lyrics = await controller.loadLyrics(song);
      if (mounted) {
        setState(() {
          _lyrics = lyrics;
          _loadingLyrics = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SongController>(
      builder: (context, controller, _) {
        final song = controller.currentSong;
        if (song == null) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D0D15),
            body: Center(child: Text("Tidak ada lagu yang diputar", style: TextStyle(color: Colors.white54))),
          );
        }

        // Jika lagu berubah, panggil _loadLyricsIfNeeded
        if (_currentSongId != song.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadLyricsIfNeeded();
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFF0D0D15),
          body: SafeArea(
            child: Column(
              children: [
                // Header dengan tombol close
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 30),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "Now Playing",
                        style: TextStyle(color: Colors.white54, fontSize: 14, letterSpacing: 1),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                // Tab selector
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C29),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      _buildTabButton("Cover", 0),
                      _buildTabButton("Lirik", 1),
                    ],
                  ),
                ),
                Expanded(
                  child: _selectedTab == 0
                      ? _buildCoverSection(controller, song)
                      : _buildLyricsSection(),
                ),
                // Slider durasi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                          activeTrackColor: Colors.orange,
                          inactiveTrackColor: Colors.white24,
                          thumbColor: Colors.orange,
                          overlayColor: Colors.orange.withOpacity(0.2),
                        ),
                        child: Slider(
                          value: controller.duration.inSeconds > 0
                              ? controller.position.inSeconds.toDouble()
                              : 0,
                          max: controller.duration.inSeconds > 0
                              ? controller.duration.inSeconds.toDouble()
                              : 1,
                          onChanged: (value) {
                            controller.seek(Duration(seconds: value.toInt()));
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(controller.position),
                              style: const TextStyle(color: Colors.white54, fontSize: 13),
                            ),
                            Text(
                              _formatDuration(controller.duration),
                              style: const TextStyle(color: Colors.white54, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Tombol kontrol
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildControlButton(
                      icon: Icons.skip_previous,
                      size: 40,
                      onPressed: () => controller.playPrevious(),
                    ),
                    const SizedBox(width: 32),
                    _buildPlayPauseButton(controller),
                    const SizedBox(width: 32),
                    _buildControlButton(
                      icon: Icons.skip_next,
                      size: 40,
                      onPressed: () => controller.playNext(),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabButton(String title, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
            if (index == 1 && _lyrics.isEmpty) {
              _loadLyricsIfNeeded();
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: _selectedTab == index ? Colors.orange : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: _selectedTab == index ? Colors.white : Colors.white54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoverSection(SongController controller, Song song) {
    return Column(
      children: [
        const Spacer(),
        Hero(
          tag: "album_art",
          child: Container(
            height: 280,
            width: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
              image: song.coverAssetPath != null
                  ? DecorationImage(
                image: AssetImage(song.coverAssetPath!),
                fit: BoxFit.cover,
              )
                  : null,
            ),
            child: song.coverAssetPath == null
                ? Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.orange.shade800, Colors.orange.shade400],
                ),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(Icons.music_note, size: 100, color: Colors.white),
            )
                : null,
          ),
        ),
        const SizedBox(height: 40),
        // Judul & Artist di kiri, Favorit di kanan
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      song.artist,
                      style: const TextStyle(color: Colors.white54, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => controller.toggleFavorite(song),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: controller.isFavorite(song)
                        ? Colors.redAccent.withOpacity(0.2)
                        : Colors.transparent,
                  ),
                  child: Icon(
                    controller.isFavorite(song) ? Icons.favorite : Icons.favorite_border,
                    color: controller.isFavorite(song) ? Colors.redAccent : Colors.white70,
                    size: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildLyricsSection() {
    if (_loadingLyrics) {
      return const Center(child: CircularProgressIndicator(color: Colors.orange));
    }
    if (_lyrics.isEmpty) {
      return const Center(
        child: Text(
          "Lirik tidak tersedia\n\nTambahkan file .txt di folder assets/lyrics/",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Text(
        _lyrics,
        style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required double size, required VoidCallback onPressed}) {
    return IconButton(
      icon: Icon(icon, color: Colors.white, size: size),
      onPressed: onPressed,
      splashRadius: 30,
    );
  }

  Widget _buildPlayPauseButton(SongController controller) {
    return GestureDetector(
      onTap: () => controller.togglePlayPause(),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.orange.withOpacity(0.4), blurRadius: 12, spreadRadius: 2),
          ],
        ),
        child: Icon(
          controller.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
          color: Colors.orange,
          size: 70,
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}