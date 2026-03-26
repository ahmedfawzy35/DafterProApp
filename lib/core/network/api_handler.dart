import 'package:dio/dio.dart';
import '../error/exceptions.dart';
import 'api_response.dart';
import 'package:get/get.dart' hide Response;
import '../constants/app_strings.dart';

class ApiHandler {
  Future<T> request<T>({
    required Future<Response> call,
    required T Function(dynamic) converter,
  }) async {
    try {
      final response = await call;
      final apiResponse = ApiResponse<T>.fromJson(response.data, converter);

      if (apiResponse.isSuccess) {
        if (apiResponse.data == null && T == String) {
          return '' as T;
        }
        return apiResponse.data as T;
      }
      throw ServerException(
          message: apiResponse.message ?? AppStrings.serverError.tr);
    } on DioException catch (e) {
      _throwDioException(e);
      // Fallback
      throw ServerException(message: AppStrings.unexpectedError.tr);
    } catch (e) {
      throw ServerException(
          message: '${AppStrings.unexpectedError.tr}: $e');
    }
  }

  void _throwDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      throw NetworkException();
    }
    
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      if (statusCode == 401) {
        throw UnauthorizedException(code: '401');
      } else if (statusCode == 403) {
        throw UnauthorizedException(code: '403');
      }

      String? backendMessage;
      try {
        final apiResponse =
            ApiResponse.fromJson(error.response!.data, (data) => data);
        backendMessage = apiResponse.message;
      } catch (_) {}

      throw ServerException(
        message: backendMessage ?? '${AppStrings.serverError.tr} $statusCode',
        code: statusCode?.toString(),
      );
    }
    throw ServerException(message: error.message ?? AppStrings.networkError.tr);
  }
}
