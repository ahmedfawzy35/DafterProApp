import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

abstract class ILoggerService {
  void debug(String message, {dynamic data, String? tag});
  void info(String message, {dynamic data, String? tag});
  void warning(String message, {dynamic data, String? tag});
  void error(String message, {dynamic error, StackTrace? stackTrace, String? tag});
  
  /// Specialized method for network logging with timing
  void logNetworkRequest(String method, String url, {dynamic headers, dynamic body});
  void logNetworkResponse(String method, String url, int statusCode, {dynamic body, Duration? duration});
  void logNetworkError(String method, String url, {dynamic error, int? statusCode});

  /// Sanitizes sensitive data from maps or strings
  dynamic sanitize(dynamic data);
}

class LoggerServiceImpl implements ILoggerService {
  final Logger _logger;
  
  // Sensitive keys to scrub
  static const _sensitiveKeys = {
    'authorization',
    'token',
    'access_token',
    'refresh_token',
    'password',
    'oldpassword',
    'newpassword',
    'secret',
    'client_secret',
  };

  static const _maxPayloadLength = 500;

  LoggerServiceImpl()
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 8,
            lineLength: 100,
            colors: true,
            printEmojis: true,
            dateTimeFormat: DateTimeFormat.dateAndTime,
          ),
          filter: DevelopmentFilter(), // Only logs in debug mode by default
        );

  @override
  void debug(String message, {dynamic data, String? tag}) {
    if (kDebugMode) {
      final formatted = _formatMessage(message, data, tag);
      _logger.d(formatted);
    }
  }

  @override
  void info(String message, {dynamic data, String? tag}) {
    final formatted = _formatMessage(message, data, tag);
    _logger.i(formatted);
  }

  @override
  void warning(String message, {dynamic data, String? tag}) {
    final formatted = _formatMessage(message, data, tag);
    _logger.w(formatted);
  }

  @override
  void error(String message, {dynamic error, StackTrace? stackTrace, String? tag}) {
    final prefix = tag != null ? '[$tag] ' : '';
    _logger.e('$prefix$message', error: error, stackTrace: stackTrace);
  }

  @override
  void logNetworkRequest(String method, String url, {dynamic headers, dynamic body}) {
    if (!kDebugMode) return;
    
    final cleanHeaders = sanitize(headers);
    final cleanBody = sanitize(body);
    
    final buffer = StringBuffer();
    buffer.writeln('Network Request ➔ $method $url');
    if (cleanHeaders != null) buffer.writeln('Headers: $cleanHeaders');
    if (cleanBody != null) buffer.writeln('Body: ${_truncate(cleanBody.toString())}');
    
    _logger.d(buffer.toString());
  }

  @override
  void logNetworkResponse(String method, String url, int statusCode, {dynamic body, Duration? duration}) {
    if (!kDebugMode) return;
    
    final cleanBody = sanitize(body);
    final timeStr = duration != null ? ' (${duration.inMilliseconds}ms)' : '';
    
    final buffer = StringBuffer();
    buffer.writeln('Network Response ◀ $method $url [$statusCode]$timeStr');
    if (cleanBody != null) buffer.writeln('Body: ${_truncate(cleanBody.toString())}');
    
    _logger.i(buffer.toString());
  }

  @override
  void logNetworkError(String method, String url, {dynamic error, int? statusCode}) {
    final statusStr = statusCode != null ? ' [$statusCode]' : '';
    _logger.e('Network Error ✘ $method $url$statusStr', error: error);
  }

  @override
  dynamic sanitize(dynamic data) {
    if (data == null) return null;
    
    if (data is Map) {
      final Map<String, dynamic> cleanMap = {};
      data.forEach((key, value) {
        final lowerKey = key.toString().toLowerCase().replaceAll('-', '').replaceAll('_', '');
        if (_sensitiveKeys.contains(lowerKey)) {
          cleanMap[key.toString()] = '[SCRUBBED]';
        } else if (value is Map || value is List) {
          cleanMap[key.toString()] = sanitize(value);
        } else {
          cleanMap[key.toString()] = value;
        }
      });
      return cleanMap;
    }
    
    if (data is List) {
      return data.map((item) => sanitize(item)).toList();
    }
    
    return data;
  }

  String _formatMessage(String message, dynamic data, String? tag) {
    final prefix = tag != null ? '[$tag] ' : '';
    if (data == null) return '$prefix$message';
    
    final cleanData = sanitize(data);
    return '$prefix$message | Data: ${_truncate(cleanData.toString())}';
  }

  String _truncate(String text) {
    if (text.length <= _maxPayloadLength) return text;
    return '${text.substring(0, _maxPayloadLength)}... [TRUNCATED]';
  }
}
