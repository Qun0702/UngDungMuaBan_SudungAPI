import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Quản lý trạng thái đăng nhập (App State) trong toàn bộ ứng dụng.
/// Đây là phần trọng tâm của bài Tuần 09/10: App State với Provider.
class AuthProvider extends ChangeNotifier {
  static const _prefsKey = 'buynest_current_user';

  UserModel? _user;
  AuthStatus _status = AuthStatus.unknown;
  bool _isLoading = false;
  String? _errorMessage;
  String? _localAvatarPath;

  UserModel? get user => _user;
  AuthStatus get status => _status;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;

  /// Đường dẫn ảnh đại diện lưu cục bộ trên máy (không đồng bộ lên server
  /// vì API hiện chỉ hỗ trợ đăng ký/đăng nhập/khoá/đổi mật khẩu).
  String? get localAvatarPath => _localAvatarPath;

  /// Khôi phục phiên đăng nhập đã lưu (gọi lúc mở app - Splash screen)
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        _user = UserModel.fromJson(jsonDecode(raw));
        _status = AuthStatus.authenticated;
        await _loadLocalAvatar();
      } catch (_) {
        _status = AuthStatus.unauthenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final res = await AuthService.login(email: email, password: password);
      if (res.success && res.data != null) {
        if (res.data!.lock) {
          _errorMessage = 'Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.';
          _setLoading(false);
          return false;
        }
        _user = res.data;
        _status = AuthStatus.authenticated;
        await _persist();
        await _loadLocalAvatar();
        _errorMessage = null;
        _setLoading(false);
        return true;
      }
      _errorMessage = res.errorMessage ?? 'Email hoặc mật khẩu không đúng.';
      _setLoading(false);
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String fullname,
    required String password,
    required bool gender,
    String? studentCode,
    String? city,
  }) async {
    _setLoading(true);
    try {
      final res = await AuthService.register(
        email: email,
        fullname: fullname,
        password: password,
        gender: gender,
        studentCode: studentCode,
        city: city,
      );
      _errorMessage = res.success ? null : (res.errorMessage ?? 'Đăng ký thất bại.');
      _setLoading(false);
      return res.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    try {
      final res = await AuthService.forgotPassword(email);
      _errorMessage = res.success ? null : (res.errorMessage ?? 'Không thể gửi yêu cầu.');
      _setLoading(false);
      return res.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> changePassword(String oldPass, String newPass) async {
    if (_user == null) return false;
    _setLoading(true);
    try {
      final res = await AuthService.changePassword(
        userId: _user!.userId,
        oldPass: oldPass,
        newPass: newPass,
      );
      _errorMessage = res.success ? null : (res.errorMessage ?? 'Đổi mật khẩu thất bại.');
      _setLoading(false);
      return res.success && (res.data ?? false);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> lockMyAccount() async {
    if (_user == null) return false;
    _setLoading(true);
    try {
      final res = await AuthService.lockAccount(_user!.userId);
      if (res.success && (res.data ?? false)) {
        await logout();
        _setLoading(false);
        return true;
      }
      _errorMessage = res.errorMessage ?? 'Không thể khóa tài khoản.';
      _setLoading(false);
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullname,
    bool? gender,
    String? studentCode,
    String? city,
  }) async {
    if (_user == null) return false;
    _setLoading(true);
    try {
      final res = await AuthService.updateProfile(
        userId: _user!.userId,
        email: _user!.email,
        fullname: fullname,
        gender: gender,
        studentCode: studentCode,
        city: city,
        imageURL: _user!.imageURL,
      );
      if (res.success && res.data != null) {
        _user = res.data;
        await _persist();
        _errorMessage = null;
        _setLoading(false);
        return true;
      }
      _errorMessage = res.errorMessage ?? 'Không thể cập nhật thông tin.';
      _setLoading(false);
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    _status = AuthStatus.unauthenticated;
    _localAvatarPath = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    notifyListeners();
  }

  static String _avatarKey(int userId) => 'buynest_local_avatar_$userId';

  Future<void> _loadLocalAvatar() async {
    if (_user == null) {
      _localAvatarPath = null;
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_avatarKey(_user!.userId));
    if (path != null && await File(path).exists()) {
      _localAvatarPath = path;
    } else {
      _localAvatarPath = null;
    }
  }

  /// Lưu ảnh đại diện người dùng vừa chọn/chụp vào bộ nhớ máy, gắn với
  /// tài khoản đang đăng nhập. Chỉ lưu cục bộ trên thiết bị, không gửi lên server.
  Future<void> setLocalAvatar(File imageFile) async {
    if (_user == null) return;
    final docsDir = await getApplicationDocumentsDirectory();
    final ext = imageFile.path.contains('.') ? imageFile.path.split('.').last : 'jpg';
    final savedPath = '${docsDir.path}/avatar_${_user!.userId}.$ext';

    // Xoá ảnh cũ (nếu khác tên) trước khi lưu ảnh mới để tránh tồn file rác.
    if (_localAvatarPath != null && _localAvatarPath != savedPath) {
      final old = File(_localAvatarPath!);
      if (await old.exists()) await old.delete();
    }

    final savedFile = await imageFile.copy(savedPath);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_avatarKey(_user!.userId), savedFile.path);
    _localAvatarPath = savedFile.path;
    notifyListeners();
  }

  /// Xoá ảnh đại diện đã lưu cục bộ, quay về icon mặc định.
  Future<void> removeLocalAvatar() async {
    if (_user == null) return;
    if (_localAvatarPath != null) {
      final f = File(_localAvatarPath!);
      if (await f.exists()) await f.delete();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_avatarKey(_user!.userId));
    _localAvatarPath = null;
    notifyListeners();
  }

  Future<void> _persist() async {
    if (_user == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_user!.toJson()));
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
