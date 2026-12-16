import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/song_controller.dart';
import '../controllers/user_controller.dart';
import '../models/song_model.dart';
import '../theme/app_theme.dart';
import '../widgets/cover_image.dart';
import '../widgets/mini_player.dart';
import 'library_screen.dart';
import 'player_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

// ======================= SHELL (nav bar + mini player) =======================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  Route _playerRoute() {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => const PlayerScreen(),
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeContent(
        onSearchTap: () => setState(() => _index = 2),
        onProfileTap: () => setState(() => _index = 3),
      ),
      const LibraryScreen(),
      const SearchScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          IndexedStack(index: _index, children: pages),
          Positioned(
            left: 12,
            right: 12,
            bottom: 8,
            child: MiniPlayer(
              onTap: () => Navigator.push(context, _playerRoute()),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: AppColors.textSecondary),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primarySoft),
            label: "Beranda",
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined, color: AppColors.textSecondary),
            selectedIcon: Icon(Icons.library_music_rounded, color: AppColors.primarySoft),
            label: "Koleksi",
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
            selectedIcon: Icon(Icons.search_rounded, color: AppColors.primarySoft),
            label: "Temukan",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: AppColors.textSecondary),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primarySoft),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}

// ============================== ISI BERANDA ==============================
class HomeContent extends StatelessWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onProfileTap;

  const HomeContent({
    super.key,
    required this.onSearchTap,
    required this.onProfileTap,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return "Selamat pagi";
    if (hour < 15) return "Selamat siang";
    if (hour < 18) return "Selamat sore";
    return "Selamat malam";
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bg],
          stops: [0.0, 0.45],
        ),
      ),
      child: Consumer<SongController>(
        builder: (context, c, _) {
          final songs = c.songs;
          final favorites = c.favoriteSongs;
          final newest = songs.reversed.take(8).toList();

          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: _Header(greeting: _greeting(), onProfileTap: onProfileTap),
                ),
              ),
              SliverToBoxAdapter(child: _SearchShortcut(onTap: onSearchTap)),
              SliverToBoxAdapter(child: _HeroCard(controller: c)),
              if (favorites.isNotEmpty) ...[
                const SliverToBoxAdapter(child: _SectionTitle("Favoritmu")),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 64,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: favorites.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) =>
                          _FavoritePill(song: favorites[i], controller: c),
                    ),
                  ),
                ),
              ],
              if (songs.isNotEmpty) ...[
                const SliverToBoxAdapter(child: _SectionTitle("Baru Ditambahkan")),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 205,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: newest.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, i) =>
                          _AlbumCard(song: newest[i], controller: c),
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: _SectionTitle("Semua Lagu", trailing: "${songs.length} lagu"),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _SongRow(song: songs[i], index: i, controller: c),
                  childCount: songs.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          );
        },
      ),
    );
  }
}

// ------------------------------- Header -------------------------------
class _Header extends StatelessWidget {
  final String greeting;
  final VoidCallback onProfileTap;
  const _Header({required this.greeting, required this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$greeting, ${user.userName}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Tembang",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: CircleAvatar(
                radius: 22,
                backgroundImage: AssetImage(user.avatarPath),
                backgroundColor: AppColors.surfaceHigh,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------- Search shortcut ---------------------------
class _SearchShortcut extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchShortcut({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 22),
              SizedBox(width: 10),
              Text(
                "Cari lagu atau artis...",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------ Hero card ------------------------------
class _HeroCard extends StatelessWidget {
  final SongController controller;
  const _HeroCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final song = c.currentSong ?? (c.songs.isNotEmpty ? c.songs.first : null);

    if (song == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Row(
            children: [
              Icon(Icons.library_music_rounded, color: AppColors.primarySoft, size: 36),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  "Belum ada lagu. Tambahkan lewat Profil → Tambah Lagu Baru.",
                  style: TextStyle(color: AppColors.textSecondary, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isCurrent = c.currentSong?.id == song.id;
    final playing = isCurrent && c.isPlaying;
    final fav = c.isFavorite(song);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.35),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isCurrent ? "SEDANG DIPUTAR" : "MULAI DENGARKAN",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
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
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (isCurrent) {
                            c.togglePlayPause();
                          } else {
                            c.playSong(song);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                playing ? "Jeda" : "Putar",
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => c.toggleFavorite(song),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.18),
                          ),
                          child: Icon(
                            fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: CoverImage(
                path: song.coverAssetPath,
                size: 108,
                radius: 24,
                iconSize: 44,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------- Section title ----------------------------
class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  const _SectionTitle(this.title, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                color: AppColors.primarySoft,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------- Favorite pill ----------------------------
class _FavoritePill extends StatelessWidget {
  final Song song;
  final SongController controller;
  const _FavoritePill({required this.song, required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.playSong(song),
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            CoverImage(path: song.coverAssetPath, size: 48, radius: 12, iconSize: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------- Album card -----------------------------
class _AlbumCard extends StatelessWidget {
  final Song song;
  final SongController controller;
  const _AlbumCard({required this.song, required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.playSong(song),
      child: SizedBox(
        width: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoverImage(path: song.coverAssetPath, size: 140, radius: 24, iconSize: 52),
            const SizedBox(height: 10),
            Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              song.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------ Song row ------------------------------
class _SongRow extends StatelessWidget {
  final Song song;
  final int index;
  final SongController controller;
  const _SongRow({required this.song, required this.index, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final isCurrent = c.currentSong?.id == song.id;
    final playing = isCurrent && c.isPlaying;
    final fav = c.isFavorite(song);

    final subColor = isCurrent ? Colors.white70 : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Material(
        color: isCurrent ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (isCurrent) {
              c.togglePlayPause();
            } else {
              c.playSong(song);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    (index + 1).toString().padLeft(2, '0'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: subColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                CoverImage(path: song.coverAssetPath, size: 48, radius: 14, iconSize: 22),
                const SizedBox(width: 12),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: subColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => c.toggleFavorite(song),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: fav
                        ? (isCurrent ? Colors.white : AppColors.heart)
                        : subColor,
                    size: 22,
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? Colors.white
                        : AppColors.primary.withOpacity(0.15),
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: isCurrent ? AppColors.primary : AppColors.primarySoft,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
