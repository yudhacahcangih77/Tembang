import 'package:flutter/material.dart';

/// Palet warna Tembang (diambil dari referensi: navy gelap + biru terang).
class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF070B18);
  static const Color bgTop = Color(0xFF101C45);
  static const Color surface = Color(0xFF121B36);
  static const Color surfaceHigh = Color(0xFF1B2749);
  static const Color primary = Color(0xFF3F7BFF);
  static const Color primarySoft = Color(0xFF7FA8FF);
  static const Color textSecondary = Color(0xFF8E9ABF);
  static const Color heart = Color(0xFFFF5C7A);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F86FF), Color(0xFF2347B8)],
  );

  // Dipakai sebagai gambar pengganti kalau cover lagu belum ada.
  static const LinearGradient coverGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2F5FE0), Color(0xFF6EA8FF)],
  );
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.primarySoft,
        surface: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primary.withOpacity(0.22),
        elevation: 0,
        height: 68,
      ),
    );
  }
}
