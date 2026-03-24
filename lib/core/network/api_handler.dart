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

      if (apiResponse.isSuccess ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300)) {
        if (apiResponse.data == null && T == String) {
          return '' as T;
        }
        return apiResponse.data as T;
      }
      throw ServerException(
          message: apiResponse.message ?? AppStrings.serverError.tr);
    } on DioException catch (e) {
      throw ServerException(message: _handleDioError(e));
    } catch (e) {
      throw ServerException(
          message: '${AppStrings.unexpectedError.tr}: $e');
    }
  }

  String _handleDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return AppStrings.connectionTimeout.tr;
    }
    if (error.type == DioExceptionType.connectionError) {
      return AppStrings.cannotConnectServer.tr;
    }
    if (error.response != null) {
      try {
        final apiResponse =
            ApiResponse.fromJson(error.response!.data, (data) => data);
        return apiResponse.message ??
            '${AppStrings.serverError.tr} ${error.response!.statusCode}';
      } catch (_) {
        return '${AppStrings.serverError.tr} ${error.response!.statusCode}';
      }
    }
    return error.message ?? AppStrings.networkError.tr;
  }
}
