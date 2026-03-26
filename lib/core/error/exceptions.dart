class ServerException implements Exception {
  final String message;
  final String? code;

  ServerException({required this.message, this.code});

  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;

  CacheException({required this.message});
}

class UnauthorizedException implements Exception {
  final String message;
  final String? code;

  UnauthorizedException({this.message = 'Unauthorized access', this.code});
}

class NetworkException implements Exception {
  final String message;

  NetworkException({this.message = 'Network Error'});
}
