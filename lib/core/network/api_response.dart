class ApiResponse<T> {
  final bool isSuccess;
  final String? message;
  final T? data;
  final List<String>? errors;
  final int? statusCode;

  ApiResponse({
    required this.isSuccess,
    this.message,
    this.data,
    this.errors,
    this.statusCode,
  });

  /// Standard factory — parses backend `ApiResponse<T>`.
  /// Handles both `isSuccess` and `success` field names for backwards compat.
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT, {
    int? statusCode,
  }) {
    return ApiResponse<T>(
      isSuccess: json['isSuccess'] as bool? ?? json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
      errors: (json['errors'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      statusCode: statusCode,
    );
  }

  /// Use for endpoints that return no body (void responses).
  factory ApiResponse.empty() => ApiResponse<T>(isSuccess: true);

  bool get hasErrors => errors != null && errors!.isNotEmpty;
}
