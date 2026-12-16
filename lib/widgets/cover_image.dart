import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Menampilkan cover lagu.
/// - Kalau path null / file nggak ketemu -> tampil gradient + ikon musik (nggak crash).
/// - Path boleh "covers/x.jpg" atau "assets/covers/x.jpg", dua-duanya jalan.
class CoverImage extends StatelessWidget {
  final String? path;
  final double? size;
  final double radius;
  final double iconSize;

  const CoverImage({
    super.key,
    required this.path,
    this.size,
    this.radius = 16,
    this.iconSize = 28,
  });

  static String? _normalize(String? p) {
    if (p == null || p.trim().isEmpty) return null;
    return p.startsWith('assets/') ? p : 'assets/$p';
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.coverGradient),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white.withOpacity(0.85),
          size: iconSize,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetPath = _normalize(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: assetPath == null
            ? _placeholder()
            : Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(),
              ),
      ),
    );
  }
}
