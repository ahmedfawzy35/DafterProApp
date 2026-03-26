import 'package:dio/dio.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/io.dart';
import '../constants/api_constants.dart';
import '../services/token_manager.dart';
import '../services/logger_service.dart';
import 'auth_interceptor.dart';
import 'logging_interceptor.dart';

class DioClient {
  late final Dio dio;

  DioClient(TokenManager tokenManager, ILoggerService logger) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Auth interceptor uses TokenManager as source of truth
    dio.interceptors.add(AuthInterceptor(tokenManager, dio, logger));

    if (kDebugMode) {
      dio.interceptors.add(LoggingInterceptor(logger));

      // Accept self-signed dev certificates
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          return client;
        },
      );
    }
  }
}
