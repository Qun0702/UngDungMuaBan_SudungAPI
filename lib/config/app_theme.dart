import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// BuyNest design system
/// Bảng màu chủ đạo: xanh ngọc (teal/emerald) làm màu thương hiệu,
/// cam san hô làm màu nhấn cho giá / khuyến mãi.
/// Một bảng phối màu thương hiệu mà người dùng có thể chọn trong phần
/// Cá nhân > Khác > Giao diện.
class ThemePalette {
  final String id;
  final String label;
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final List<Color> heroGradient;

  const ThemePalette({
    required this.id,
    required this.label,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.heroGradient,
  });
}

class AppColors {
  AppColors._();

  // Các màu bên dưới là màu thương hiệu chính - CÓ THỂ đổi lúc chạy thông qua
  // AppColors.applyPalette() khi người dùng chọn giao diện khác trong phần Cá nhân.
  static Color primary = const Color(0xFF0F9D82); // xanh ngọc chủ đạo (mặc định)
  static Color primaryDark = const Color(0xFF08715D);
  static Color primaryLight = const Color(0xFFE3F6F1);
  static List<Color> heroGradient = const [Color(0xFF0F9D82), Color(0xFF13BE9E)];

  static const Color accent = Color(0xFFFF7A59); // cam san hô - giá/khuyến mãi
  static const Color accentLight = Color(0xFFFFE7DF);

  static const Color background = Color(0xFFF7F9F9);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF1C2B29);
  static const Color textSecondary = Color(0xFF6C7A78);
  static const Color textHint = Color(0xFFA6B0AE);

  static const Color border = Color(0xFFE7EEEC);
  static const Color success = Color(0xFF2ECC71);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF5A623);

  /// Danh sách giao diện màu để người dùng lựa chọn.
  static const List<ThemePalette> palettes = [
    ThemePalette(
      id: 'teal',
      label: 'Xanh ngọc',
      primary: Color(0xFF0F9D82),
      primaryDark: Color(0xFF08715D),
      primaryLight: Color(0xFFE3F6F1),
      heroGradient: [Color(0xFF0F9D82), Color(0xFF13BE9E)],
    ),
    ThemePalette(
      id: 'blue',
      label: 'Xanh dương',
      primary: Color(0xFF2563EB),
      primaryDark: Color(0xFF1D4ED8),
      primaryLight: Color(0xFFE7EEFF),
      heroGradient: [Color(0xFF2563EB), Color(0xFF3B82F6)],
    ),
    ThemePalette(
      id: 'purple',
      label: 'Tím',
      primary: Color(0xFF7C3AED),
      primaryDark: Color(0xFF5B21B6),
      primaryLight: Color(0xFFF1E8FE),
      heroGradient: [Color(0xFF7C3AED), Color(0xFFA855F7)],
    ),
    ThemePalette(
      id: 'pink',
      label: 'Hồng',
      primary: Color(0xFFDB2777),
      primaryDark: Color(0xFF9D174D),
      primaryLight: Color(0xFFFCE7F3),
      heroGradient: [Color(0xFFDB2777), Color(0xFFEC4899)],
    ),
    ThemePalette(
      id: 'orange',
      label: 'Cam',
      primary: Color(0xFFEA580C),
      primaryDark: Color(0xFFC2410C),
      primaryLight: Color(0xFFFFEDD5),
      heroGradient: [Color(0xFFEA580C), Color(0xFFFB923C)],
    ),
    ThemePalette(
      id: 'red',
      label: 'Đỏ',
      primary: Color(0xFFDC2626),
      primaryDark: Color(0xFFB91C1C),
      primaryLight: Color(0xFFFEE2E2),
      heroGradient: [Color(0xFFDC2626), Color(0xFFEF4444)],
    ),
    ThemePalette(
      id: 'green',
      label: 'Xanh lá',
      primary: Color(0xFF16A34A),
      primaryDark: Color(0xFF15803D),
      primaryLight: Color(0xFFDCFCE7),
      heroGradient: [Color(0xFF16A34A), Color(0xFF22C55E)],
    ),
  ];

  /// Áp dụng một bảng màu mới cho toàn app. Gọi kèm ThemeProvider để lưu lựa chọn.
  static void applyPalette(ThemePalette palette) {
    primary = palette.primary;
    primaryDark = palette.primaryDark;
    primaryLight = palette.primaryLight;
    heroGradient = palette.heroGradient;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 13.5, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
      labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      textTheme: textTheme,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        error: AppColors.error,
        surface: AppColors.surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.textHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: AppColors.primary, width: 1.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.zero,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        labelStyle: textTheme.bodyMedium,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }
}
