import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/song_controller.dart';
import '../models/song_model.dart';
import '../theme/app_theme.dart';
import '../widgets/cover_image.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  int _tab = 0; // 0 = Lagu, 1 = Lirik

  // Future lirik di-cache per lagu, supaya nggak load ulang tiap detik
  // (layar ini rebuild terus mengikuti posisi lagu).
  Future<String>? _lyricsFuture;
  int? _lyricsSongId;

  Future<String> _lyricsFor(SongController c, Song song) {
    if (_lyricsFuture == null || _lyricsSongId != song.id) {
      _lyricsSongId = song.id;
      _lyricsFuture = c.loadLyrics(song);
    }
    return _lyricsFuture!;
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SongController>(
      builder: (context, c, _) {
        final song = c.currentSong;
        if (song == null) {
          return const Scaffold(
            backgroundColor: AppColors.bg,
            body: Center(
              child: Text(
                "Tidak ada lagu yang diputar",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: Stack(
            children: [
              // Background: cover diburamkan
              Positioned.fill(
                child: ClipRect(
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                    child: CoverImage(path: song.coverAssetPath, radius: 0),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.bg.withOpacity(0.55),
                        AppColors.bg.withOpacity(0.92),
                        AppColors.bg,
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _topBar(context),
                    _tabSwitcher(),
                    const SizedBox(height: 8),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _tab == 0
                            ? _coverView(c, song)
                            : _lyricsView(c, song),
                      ),
                    ),
                    _progress(c),
                    const SizedBox(height: 8),
                    _controls(c),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------------------ Top bar ------------------------------
  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            color: Colors.white,
            iconSize: 32,
          ),
          const Text(
            "SEDANG DIPUTAR",
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // --------------------------- Tab Lagu / Lirik ---------------------------
  Widget _tabSwitcher() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 70, vertical: 6),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _tabItem("Lagu", 0),
          _tabItem("Lirik", 1),
        ],
      ),
    );
  }

  Widget _tabItem(String label, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------ Tab: Lagu ------------------------------
  Widget _coverView(SongController c, Song song) {
    return LayoutBuilder(
      key: const ValueKey('cover'),
      builder: (context, box) {
        final size = math
            .min(box.maxWidth - 64, box.maxHeight - 120)
            .clamp(150.0, 340.0)
            .toDouble();
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 40,
                    spreadRadius: 2,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: CoverImage(
                path: song.coverAssetPath,
                size: size,
                radius: 32,
                iconSize: 90,
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: _infoRow(c, song),
            ),
          ],
        );
      },
    );
  }

  Widget _infoRow(SongController c, Song song) {
    final fav = c.isFavorite(song);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                song.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                song.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _favButton(c, song, fav),
      ],
    );
  }

  Widget _favButton(SongController c, Song song, bool fav) {
    return GestureDetector(
      onTap: () => c.toggleFavorite(song),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fav
              ? AppColors.heart.withOpacity(0.18)
              : Colors.white.withOpacity(0.08),
        ),
        child: Icon(
          fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: fav ? AppColors.heart : Colors.white70,
          size: 26,
        ),
      ),
    );
  }

  // ------------------------------ Tab: Lirik ------------------------------
  Widget _lyricsView(SongController c, Song song) {
    return Column(
      key: const ValueKey('lyrics'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
          child: Row(
            children: [
              CoverImage(path: song.coverAssetPath, size: 52, radius: 14, iconSize: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      song.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              _favButton(c, song, c.isFavorite(song)),
            ],
          ),
        ),
        Expanded(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(28),
            ),
            child: FutureBuilder<String>(
              future: _lyricsFor(c, song),
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                final text = (snap.data ?? '').trim();
                if (snap.hasError || text.isEmpty) return _noLyrics();
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      height: 1.7,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _noLyrics() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lyrics_outlined, color: AppColors.textSecondary, size: 48),
            SizedBox(height: 14),
            Text(
              "Lirik belum tersedia",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6),
            Text(
              "Lirik untuk lagu ini belum ditambahkan.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------- Progress & kontrol -------------------------
  Widget _progress(SongController c) {
    final totalMs = c.duration.inMilliseconds;
    final maxV = totalMs > 0 ? totalMs.toDouble() : 1.0;
    final value = c.position.inMilliseconds.toDouble().clamp(0.0, maxV).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
              overlayColor: AppColors.primary.withOpacity(0.2),
            ),
            child: Slider(
              value: value,
              max: maxV,
              onChanged: totalMs > 0
                  ? (v) => c.seek(Duration(milliseconds: v.toInt()))
                  : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _fmt(c.position),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                Text(
                  _fmt(c.duration),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(SongController c) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => c.playPrevious(),
          icon: const Icon(Icons.skip_previous_rounded),
          color: Colors.white,
          iconSize: 44,
        ),
        const SizedBox(width: 24),
        GestureDetector(
          onTap: () => c.togglePlayPause(),
          child: Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.5),
                  blurRadius: 24,
                  spreadRadius: 1,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
        ),
        const SizedBox(width: 24),
        IconButton(
          onPressed: () => c.playNext(),
          icon: const Icon(Icons.skip_next_rounded),
          color: Colors.white,
          iconSize: 44,
        ),
      ],
    );
  }
}
