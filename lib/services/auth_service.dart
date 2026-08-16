import '../config/api_config.dart';
import '../models/api_response.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  /// Đăng ký tài khoản mới
  static Future<ApiResponse<String>> register({
    required String email,
    required String fullname,
    required String password,
    required bool gender,
    String? studentCode,
    String? city,
    String? imageURL,
  }) async {
    final json = await ApiService.post(ApiConfig.register, body: {
      'email': email,
      'fullname': fullname,
      'password': password,
      'gender': gender,
      'studentCode': studentCode ?? '',
      'city': city ?? '',
      'imageURL': imageURL ?? '',
    });
    return ApiResponse<String>.fromJson(json, (d) => d.toString());
  }

  /// Đăng nhập - trả về thông tin User đầy đủ
  static Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async {
    final json = await ApiService.post(
      ApiConfig.login,
      query: {'email': email, 'password': password},
    );
    return ApiResponse<UserModel>.fromJson(
      json,
      (d) => UserModel.fromJson(d as Map<String, dynamic>),
    );
  }

  /// Quên mật khẩu - gửi email khôi phục
  static Future<ApiResponse<String>> forgotPassword(String email) async {
    final json = await ApiService.post(
      ApiConfig.forgotPassword,
      query: {'email': email},
    );
    return ApiResponse<String>.fromJson(json, (d) => d.toString());
  }

  /// Đổi mật khẩu
  static Future<ApiResponse<bool>> changePassword({
    required int userId,
    required String oldPass,
    required String newPass,
  }) async {
    final json = await ApiService.put(
      ApiConfig.changePassword(userId),
      query: {'oldPass': oldPass, 'newPass': newPass},
    );
    return ApiResponse<bool>.fromJson(json, (d) => d == true);
  }

  /// Cập nhật thông tin cá nhân (họ tên, thành phố, giới tính, MSSV...)
  static Future<ApiResponse<UserModel>> updateProfile({
    required int userId,
    required String email,
    required String fullname,
    bool? gender,
    String? studentCode,
    String? city,
    String? imageURL,
  }) async {
    final json = await ApiService.put(ApiConfig.updateUser(userId), body: {
      'email': email,
      'fullname': fullname,
      'gender': gender,
      'studentCode': studentCode ?? '',
      'city': city ?? '',
      'imageURL': imageURL ?? '',
    });
    return ApiResponse<UserModel>.fromJson(
      json,
      (d) => UserModel.fromJson(d as Map<String, dynamic>),
    );
  }

  /// Khóa tài khoản
  static Future<ApiResponse<bool>> lockAccount(int userId) async {
    final json = await ApiService.put(ApiConfig.lockUser(userId));
    return ApiResponse<bool>.fromJson(json, (d) => d == true);
  }
}
