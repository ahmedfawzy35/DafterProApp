import 'package:dio/dio.dart';
import '../services/logger_service.dart';

class LoggingInterceptor extends Interceptor {
  final ILoggerService _logger;
  final _startTimeKey = 'request_start_time';

  LoggingInterceptor(this._logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
    
    _logger.logNetworkRequest(
      options.method,
      options.uri.toString(),
      headers: options.headers,
      body: options.data,
    );
    
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final startTime = response.requestOptions.extra[_startTimeKey] as int?;
    Duration? duration;
    if (startTime != null) {
      duration = Duration(milliseconds: DateTime.now().millisecondsSinceEpoch - startTime);
    }

    _logger.logNetworkResponse(
      response.requestOptions.method,
      response.requestOptions.uri.toString(),
      response.statusCode ?? 0,
      body: response.data,
      duration: duration,
    );
    
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.logNetworkError(
      err.requestOptions.method,
      err.requestOptions.uri.toString(),
      error: err.error ?? err.message,
      statusCode: err.response?.statusCode,
    );
    
    return super.onError(err, handler);
  }
}
