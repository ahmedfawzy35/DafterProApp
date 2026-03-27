import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../services/token_manager.dart';
import '../services/permission_service.dart';
import '../services/logger_service.dart';
import '../constants/api_constants.dart';
import '../../routes/app_routes.dart';

/// Handles 401 responses by refreshing the access token and replaying failed
/// requests. Uses a Completer-based lock so only ONE refresh call is ever
/// in-flight, regardless of how many concurrent requests trigger a 401.
class AuthInterceptor extends Interceptor {
  final TokenManager _tokenManager;
  final Dio _dio;
  final ILoggerService _logger;

  bool _isRefreshing = false;
  final _queue = <_QueuedRequest>[];

  AuthInterceptor(this._tokenManager, this._dio, this._logger);

  // ─── onRequest ────────────────────────────────────────────────────────────────

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokenManager.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return super.onRequest(options, handler);
  }

  // ─── onError ─────────────────────────────────────────────────────────────────

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return super.onError(err, handler);
    }

    // Always enqueue the failed request first
    _queue.add(_QueuedRequest(err.requestOptions, handler));

    if (_isRefreshing) {
      // Another request is already refreshing — just wait in queue.
      return;
    }

    _isRefreshing = true;

    final refreshToken = await _tokenManager.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      _flushQueueWithError(err);
      _forceLogout();
      return;
    }

    try {
      _logger.info('[AUTH-REFRESH] Starting silent refresh...', tag: 'AuthInterceptor');
      
      // Use a clean Dio instance to avoid interceptor loops
      final tokenDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );

      final response = await tokenDio.post(
        ApiConstants.refreshToken,
        data: {'token': refreshToken},
      );

      final data = response.data;
      final isSuccess =
          data?['isSuccess'] == true || data?['success'] == true;

      if (isSuccess && data?['data'] != null) {
        final payload = data['data'];
        final newAccessToken = payload['token'] as String?;
        final newRefreshToken = payload['refreshToken'] as String?;

        if (newAccessToken == null || newRefreshToken == null) {
          _logger.error('[AUTH-REFRESH] Payload missing tokens', tag: 'AuthInterceptor');
          _flushQueueWithError(err);
          _forceLogout();
          return;
        }

        await _tokenManager.saveTokens(newAccessToken, newRefreshToken);
        _logger.info('[AUTH-REFRESH] Success, replaying queue', tag: 'AuthInterceptor');
        
        // Refresh permissions immediately using the newly saved session
        try {
          await Get.find<PermissionService>().loadFromSession();
        } catch (e) {
          _logger.warning('[AUTH-REFRESH] Permission reload failed', data: e, tag: 'AuthInterceptor');
        }

        _flushQueueWithSuccess(newAccessToken);
      } else {
        _logger.warning('[AUTH-REFRESH] Invalid response from server', data: data, tag: 'AuthInterceptor');
        _flushQueueWithError(err);
        _forceLogout();
      }
    } catch (e) {
      _logger.error('[AUTH-REFRESH] Critical failure', error: e, tag: 'AuthInterceptor');
      _flushQueueWithError(err);
      _forceLogout();
    } finally {
      _isRefreshing = false;
      _queue.clear();
    }
  }

  // ─── Queue Management ────────────────────────────────────────────────────────

  /// Retry every queued request with the new access token.
  void _flushQueueWithSuccess(String newToken) {
    for (final req in _queue) {
      req.options.headers['Authorization'] = 'Bearer $newToken';
      _retryRequest(req.options, req.handler);
    }
  }

  /// Reject every queued request with the original error.
  void _flushQueueWithError(DioException err) {
    for (final req in _queue) {
      req.handler.next(err);
    }
  }

  void _retryRequest(
      RequestOptions options, ErrorInterceptorHandler handler) async {
    try {
      final response = await _dio.fetch(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  // ─── Logout ──────────────────────────────────────────────────────────────────

  void _forceLogout() async {
    await _tokenManager.clearTokens();
    if (Get.isRegistered<PermissionService>()) {
      Get.find<PermissionService>().clear();
    }
    Get.offAllNamed(Routes.LOGIN);
  }
}

class _QueuedRequest {
  final RequestOptions options;
  final ErrorInterceptorHandler handler;
  _QueuedRequest(this.options, this.handler);
}
