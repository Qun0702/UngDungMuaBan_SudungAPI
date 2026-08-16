/// Wrapper chung cho mọi response trả về từ API
/// { "success": bool, "errorId": string?, "errorMessage": string?, "data": T }
class ApiResponse<T> {
  final bool success;
  final String? errorId;
  final String? errorMessage;
  final T? data;

  ApiResponse({
    required this.success,
    this.errorId,
    this.errorMessage,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromData,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      errorId: json['errorId'],
      errorMessage: json['errorMessage'],
      data: json['data'] != null ? fromData(json['data']) : null,
    );
  }
}
