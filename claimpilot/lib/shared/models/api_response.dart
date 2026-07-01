/// Standard API Response Wrapper model.
/// Matches `{ success: bool, message: string, data: T?, errors: Any? }`.
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final dynamic errors;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  /// Factory constructor to parse response JSON.
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      errors: json['errors'],
    );
  }

  /// Construct an error response.
  factory ApiResponse.error(String errorMessage) {
    return ApiResponse<T>(
      success: false,
      message: errorMessage,
      data: null,
      errors: errorMessage,
    );
  }
}
