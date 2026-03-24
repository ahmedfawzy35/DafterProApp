class ApiResponse<T> {
  final bool isSuccess;
  final String? message;
  final T? data;
  final List<String>? errors;

  ApiResponse({
    required this.isSuccess,
    this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromJsonT) {
    return ApiResponse<T>(
      isSuccess: json['isSuccess'] as bool? ?? json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null && fromJsonT != null ? fromJsonT(json['data']) : null,
      errors: (json['errors'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
    );
  }
}
