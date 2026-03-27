import 'package:flutter/foundation.dart';
import '../constants/app_roles.dart';
import 'token_manager.dart';

/// Decodes and exposes session data from the JWT access token.
/// Use this service to determine who the current user is and what they can do.
class AuthSessionService {
  final TokenManager _tokenManager;

  AuthSessionService(this._tokenManager);

  // ─── Session State ────────────────────────────────────────────────────────────

  /// Returns true if a valid (non-expired) access token exists.
  Future<bool> get isAuthenticated async =>
      !(await _tokenManager.isAccessTokenExpired());

  // ─── Decoded Payload ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> get _payload =>
      _tokenManager.decodeAccessToken();

  // ─── User Identity ────────────────────────────────────────────────────────────

  Future<String?> get userId async {
    final p = await _payload;
    if (p == null) return null;
    // .NET NameIdentifier claim
    return _findClaim(p, [
      'sub',
      'nameid',
      'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier',
    ]);
  }

  Future<String?> get userEmail async {
    final p = await _payload;
    if (p == null) return null;
    return _findClaim(p, [
      'email',
      'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress',
    ]);
  }

  // ─── Platform User ─────────────────────────────────────────────────────────────

  /// Returns true if the current user is a platform-level authority (SuperAdmin).
  /// This is the Single Source of Truth for platform-level access logic.
  Future<bool> get isPlatformUser async {
    final p = await _payload;
    if (p == null) return false;

    // DEBUG: Print all JWT claim keys to identify what the backend sends.
    if (kDebugMode) {
      debugPrint('[AuthSessionService] JWT payload keys: ${p.keys.toList()}');
      debugPrint('[AuthSessionService] JWT payload values: $p');
    }

    // 1. Check for the explicit platform-user claim.
    //    Accepts any key that CONTAINS 'isplatformuser' (handles .NET full URN claims).
    String? claimRaw;
    for (final entry in p.entries) {
      if (entry.key.toLowerCase().contains('isplatformuser')) {
        claimRaw = entry.value?.toString().toLowerCase();
        break;
      }
    }
    final hasPlatformClaim = claimRaw == 'true' || claimRaw == '1';

    // 2. Check for the SuperAdmin role authority (also broadened to contains).
    final roleRaw = await userRole;
    final hasSuperAdminRole = roleRaw?.toLowerCase() == AppRoles.superAdmin.toLowerCase();

    if (kDebugMode) {
      debugPrint('[AuthSessionService] isPlatformUser: hasPlatformClaim=$hasPlatformClaim (raw: $claimRaw), hasSuperAdminRole=$hasSuperAdminRole (role: $roleRaw)');
    }

    return hasPlatformClaim || hasSuperAdminRole;
  }

  // ─── Role ─────────────────────────────────────────────────────────────────────

  Future<String?> get userRole async {
    final p = await _payload;
    if (p == null) return null;
    return _findClaim(p, [
      'role',
      'http://schemas.microsoft.com/ws/2008/06/identity/claims/role',
    ]);
  }

  // ─── Permissions ──────────────────────────────────────────────────────────────

  /// Returns all permission strings extracted from the JWT.
  Future<List<String>> get permissions async {
    final p = await _payload;
    if (p == null) return [];

    final List<String> perms = [];

    for (final entry in p.entries) {
      final key = entry.key.toLowerCase();
      if (key == 'permission' || key.endsWith('/permission')) {
        final value = entry.value;
        if (value is String) {
          perms.add(value);
        } else if (value is List) {
          perms.addAll(value.map((e) => e.toString()));
        }
      }
    }

    return perms;
  }

  /// Quick check: does the user have a specific permission?
  Future<bool> hasPermission(String permission) async {
    final perms = await permissions;
    return perms.contains(permission);
  }

  /// Quick check: does the user have a specific role?
  Future<bool> hasRole(String role) async {
    final r = await userRole;
    return r?.toLowerCase() == role.toLowerCase();
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  /// Case-insensitive claim lookup across multiple possible key names.
  String? _findClaim(Map<String, dynamic> payload, List<String> keys) {
    for (final key in keys) {
      for (final entry in payload.entries) {
        if (entry.key.toLowerCase() == key.toLowerCase() ||
            entry.key.toLowerCase().endsWith('/$key')) {
          return entry.value?.toString();
        }
      }
    }
    return null;
  }

  // ─── Navigation Helper ────────────────────────────────────────────────────────

  /// Returns the initial route after a successful authentication check.
  Future<String> resolveInitialRoute({
    required String platformRoute,
    required String companyRoute,
  }) async {
    return (await isPlatformUser) ? platformRoute : companyRoute;
  }
}
