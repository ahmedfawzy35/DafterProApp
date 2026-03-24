import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/cache_service.dart';

abstract class AuthLocalDataSource {
  Future<void> saveTokens(String accessToken, String refreshToken);
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService secureStorage;
  final CacheService cacheService;

  AuthLocalDataSourceImpl({required this.secureStorage, required this.cacheService});

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await secureStorage.saveToken('access_token', accessToken);
    await secureStorage.saveToken('refresh_token', refreshToken);
  }

  @override
  Future<void> clearSession() async {
    await secureStorage.clearAll();
    await cacheService.clearData();
  }
}
