/// Cấu hình chung cho việc gọi API
/// API được cung cấp bởi giảng viên - Bài thực hành 10 (Lập trình TBDD Nâng Cao)
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://myhuflit.id.vn';

  // ----- Users -----
  static const String register = '$baseUrl/api/users/register';
  static const String login = '$baseUrl/api/users/login';
  static const String forgotPassword = '$baseUrl/api/users/forgot-password';
  static String lockUser(int id) => '$baseUrl/api/users/$id/lock';
  static String changePassword(int id) => '$baseUrl/api/users/$id/password';
  static String updateUser(int id) => '$baseUrl/api/users/$id';

  // ----- Categories -----
  static const String categories = '$baseUrl/api/categories';
  static String categoryById(int id) => '$baseUrl/api/categories/$id';

  // ----- Products -----
  static const String products = '$baseUrl/api/products';
  static String productById(int id) => '$baseUrl/api/products/$id';

  // ----- Vouchers -----
  static const String vouchers = '$baseUrl/api/vouchers';
  static String voucherById(int id) => '$baseUrl/api/vouchers/$id';
  static String vouchersByUser(int userId) =>
      '$baseUrl/api/vouchers/user/$userId';
  static String voucherStatus(int id) => '$baseUrl/api/vouchers/$id/status';

  // ----- Payments -----
  static const String payments = '$baseUrl/api/payments';
  static String paymentsByUser(int userId) =>
      '$baseUrl/api/payments/user/$userId';

  static const Duration timeout = Duration(seconds: 20);
}
