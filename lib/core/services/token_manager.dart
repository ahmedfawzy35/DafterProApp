import 'package:jwt_decoder/jwt_decoder.dart';
import 'secure_storage_service.dart';

/// Single source of truth for all token operations.
/// No other class should read/write tokens from SecureStorage directly.
class TokenManager {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _rememberMeKey = 'remember_me';

  /// Buffer before actual expiry to initiate proactive refresh (2 minutes).
  static const _expiryBufferSeconds = 120;

  final SecureStorageService _storage;

  TokenManager(this._storage);

  // ─── Access Token ───────────────────────────────────────────────────────────

  Future<String?> getAccessToken() => _storage.getToken(_accessTokenKey);

  Future<void> saveAccessToken(String token) =>
      _storage.saveToken(_accessTokenKey, token);

  // ─── Refresh Token ───────────────────────────────────────────────────────────

  Future<String?> getRefreshToken() => _storage.getToken(_refreshTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.saveToken(_refreshTokenKey, token);

  // ─── Save Both ────────────────────────────────────────────────────────────────

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _storage.saveToken(_accessTokenKey, accessToken);
    await _storage.saveToken(_refreshTokenKey, refreshToken);
  }

  // ─── Clear ────────────────────────────────────────────────────────────────────

  Future<void> clearTokens() async {
    await _storage.deleteToken(_accessTokenKey);
    await _storage.deleteToken(_refreshTokenKey);
  }

  // ─── Expiry Check ─────────────────────────────────────────────────────────────

  /// Returns true if the access token is missing OR will expire within the buffer window.
  Future<bool> isAccessTokenExpired() async {
    final token = await getAccessToken();
    if (token == null || token.isEmpty) return true;
    try {
      if (JwtDecoder.isExpired(token)) return true;
      // Check buffer: expire early if within 2 minutes
      final expiry = JwtDecoder.getExpirationDate(token);
      final bufferExpiry =
          expiry.subtract(const Duration(seconds: _expiryBufferSeconds));
      return DateTime.now().isAfter(bufferExpiry);
    } catch (_) {
      return true;
    }
  }

  // ─── Decode ───────────────────────────────────────────────────────────────────

  /// Returns the decoded JWT payload map or null if token is missing/invalid.
  Future<Map<String, dynamic>?> decodeAccessToken() async {
    final token = await getAccessToken();
    if (token == null || token.isEmpty) return null;
    try {
      return JwtDecoder.decode(token);
    } catch (_) {
      return null;
    }
  }

  // ─── RememberMe ───────────────────────────────────────────────────────────────

  Future<void> setRememberMe(bool value) async {
    if (value) {
      await _storage.saveToken(_rememberMeKey, 'true');
    } else {
      await _storage.deleteToken(_rememberMeKey);
    }
  }

  Future<bool> getRememberMe() async {
    final value = await _storage.getToken(_rememberMeKey);
    return value == 'true';
  }

  // ─── Full Session Clear ───────────────────────────────────────────────────────

  /// Clears tokens but preserves RememberMe flag if desired.
  Future<void> clearSession({bool keepRememberMe = false}) async {
    final rememberMe = keepRememberMe ? await getRememberMe() : false;
    await _storage.clearAll();
    if (keepRememberMe && rememberMe) {
      await setRememberMe(true);
    }
  }
}
