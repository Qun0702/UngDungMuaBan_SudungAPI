import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_theme.dart';

/// Quản lý giao diện màu (palette) hiện tại của app.
/// Lựa chọn của người dùng được lưu lại bằng SharedPreferences nên vẫn còn
/// sau khi thoát và mở lại app.
class ThemeProvider extends ChangeNotifier {
  static const _prefsKey = 'app_theme_palette_id';

  String _paletteId = AppColors.palettes.first.id;

  String get paletteId => _paletteId;

  ThemePalette get currentPalette => AppColors.palettes.firstWhere(
        (p) => p.id == _paletteId,
        orElse: () => AppColors.palettes.first,
      );

  /// Đọc giao diện đã lưu (nếu có) và áp dụng ngay khi app khởi động.
  Future<void> loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_prefsKey);
      if (savedId != null && AppColors.palettes.any((p) => p.id == savedId)) {
        _paletteId = savedId;
        AppColors.applyPalette(currentPalette);
        notifyListeners();
      }
    } catch (_) {
      // Nếu không đọc được thì giữ nguyên giao diện mặc định.
    }
  }

  /// Đổi sang một giao diện màu khác và lưu lại lựa chọn.
  Future<void> selectPalette(String id) async {
    if (id == _paletteId) return;
    final palette = AppColors.palettes.firstWhere(
      (p) => p.id == id,
      orElse: () => AppColors.palettes.first,
    );
    _paletteId = id;
    AppColors.applyPalette(palette);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, id);
    } catch (_) {
      // Bỏ qua lỗi lưu trữ - giao diện vẫn được áp dụng cho phiên hiện tại.
    }
  }
}
