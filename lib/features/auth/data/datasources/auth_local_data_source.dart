import '../../../../core/services/token_manager.dart';
import '../../../../core/services/cache_service.dart';

abstract class AuthLocalDataSource {
  Future<void> saveTokens(String accessToken, String refreshToken);
  Future<void> clearSession();
}

/// Delegates all token persistence to TokenManager.
/// CacheService is cleared on logout to wipe any feature-level cache.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final TokenManager tokenManager;
  final CacheService cacheService;

  AuthLocalDataSourceImpl({
    required this.tokenManager,
    required this.cacheService,
  });

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) =>
      tokenManager.saveTokens(accessToken, refreshToken);

  @override
  Future<void> clearSession() async {
    await tokenManager.clearSession(keepRememberMe: false);
    await cacheService.clearData();
  }
}
