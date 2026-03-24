import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../services/secure_storage_service.dart';
import '../constants/api_constants.dart';

class QueuedRequest {
  final RequestOptions options;
  final ErrorInterceptorHandler handler;

  QueuedRequest(this.options, this.handler);
}

class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;
  final Dio _dio;

  bool _isRefreshing = false;
  final _queue = <QueuedRequest>[];

  AuthInterceptor(this._storageService, this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storageService.getToken('access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      if (!_isRefreshing) {
        _isRefreshing = true;
        _queue.add(QueuedRequest(err.requestOptions, handler));

        final refreshToken = await _storageService.getToken('refresh_token');
        if (refreshToken == null) {
          _isRefreshing = false;
          _forceLogout();
          return super.onError(err, handler);
        }

        try {
          // Use a fresh Dio instance to prevent infinite interceptor loops
          final tokenDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
          final response = await tokenDio.post(
            ApiConstants.refreshToken,
            data: {'token': refreshToken}, // Adjust mapped property based on DTO
          );

          if (response.data != null && 
             (response.data['isSuccess'] == true || response.data['success'] == true)) {
            final payload = response.data['data'];
            final newAccessToken = payload['token'];
            final newRefreshToken = payload['refreshToken'];

            await _storageService.saveToken('access_token', newAccessToken);
            await _storageService.saveToken('refresh_token', newRefreshToken);

            // Retry all queued requests
            for (var request in _queue) {
              request.options.headers['Authorization'] = 'Bearer $newAccessToken';
              _retryRequest(request.options, request.handler);
            }
          } else {
            _forceLogout();
          }
        } catch (e) {
          _forceLogout();
        } finally {
          _isRefreshing = false;
          _queue.clear();
        }
      } else {
        // Only queue the request if refresh is already ongoing
        _queue.add(QueuedRequest(err.requestOptions, handler));
      }
    } else {
      return super.onError(err, handler);
    }
  }

  void _retryRequest(RequestOptions options, ErrorInterceptorHandler handler) async {
    try {
      final response = await _dio.fetch(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  void _forceLogout() async {
    await _storageService.clearAll();
    // Use Get.offAllNamed(Routes.LOGIN) when routing is created
    Get.offAllNamed('/login'); 
  }
}
