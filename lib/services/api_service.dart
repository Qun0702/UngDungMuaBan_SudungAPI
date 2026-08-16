import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Exception dùng chung khi gọi API thất bại
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Lớp cơ sở bọc quanh package http, chuẩn hoá cách gọi GET/POST/PUT/DELETE
/// và cách xử lý lỗi cho toàn bộ ứng dụng.
class ApiService {
  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  static Future<Map<String, dynamic>> get(String url,
      {Map<String, dynamic>? query}) async {
    final uri = _buildUri(url, query);
    try {
      final res = await http.get(uri, headers: _headers).timeout(ApiConfig.timeout);
      return _decode(res);
    } catch (e) {
      throw ApiException(_friendlyError(e));
    }
  }

  static Future<Map<String, dynamic>> post(String url,
      {Object? body, Map<String, dynamic>? query}) async {
    final uri = _buildUri(url, query);
    try {
      final res = await http
          .post(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
          .timeout(ApiConfig.timeout);
      return _decode(res);
    } catch (e) {
      throw ApiException(_friendlyError(e));
    }
  }

  static Future<Map<String, dynamic>> put(String url,
      {Object? body, Map<String, dynamic>? query}) async {
    final uri = _buildUri(url, query);
    try {
      final res = await http
          .put(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
          .timeout(ApiConfig.timeout);
      return _decode(res);
    } catch (e) {
      throw ApiException(_friendlyError(e));
    }
  }

  static Future<Map<String, dynamic>> delete(String url,
      {Map<String, dynamic>? query}) async {
    final uri = _buildUri(url, query);
    try {
      final res = await http.delete(uri, headers: _headers).timeout(ApiConfig.timeout);
      return _decode(res);
    } catch (e) {
      throw ApiException(_friendlyError(e));
    }
  }

  static Uri _buildUri(String url, Map<String, dynamic>? query) {
    final uri = Uri.parse(url);
    if (query == null || query.isEmpty) return uri;
    final cleaned = <String, String>{};
    query.forEach((key, value) {
      if (value != null) cleaned[key] = value.toString();
    });
    return uri.replace(queryParameters: {...uri.queryParameters, ...cleaned});
  }

  static Map<String, dynamic> _decode(http.Response res) {
    if (res.body.isEmpty) {
      throw ApiException('Server không trả về dữ liệu (mã ${res.statusCode}).');
    }
    late final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw ApiException('Không thể đọc phản hồi từ server.');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return decoded;
      // Một vài endpoint có thể trả list trực tiếp - bọc lại cho đồng nhất
      return {'success': true, 'data': decoded};
    }

    final message = decoded is Map<String, dynamic>
        ? (decoded['errorMessage']?.toString() ?? 'Đã có lỗi xảy ra (${res.statusCode}).')
        : 'Đã có lỗi xảy ra (${res.statusCode}).';
    throw ApiException(message);
  }

  static String _friendlyError(Object e) {
    if (e is ApiException) return e.message;
    final msg = e.toString();
    if (msg.contains('TimeoutException')) {
      return 'Kết nối tới server quá lâu, vui lòng thử lại.';
    }
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return 'Không thể kết nối tới server. Kiểm tra lại mạng của bạn.';
    }
    return 'Đã có lỗi xảy ra, vui lòng thử lại.';
  }
}
