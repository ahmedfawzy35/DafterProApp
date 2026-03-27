import 'package:get/get.dart';
import '../constants/app_roles.dart';
import 'auth_session_service.dart';

/// The single synchronous source of truth for Role and Permission state.
/// Ensures UI checks are immediate (no FutureBuilders scattered around).
/// 
/// SOURCE STRATEGY:
/// Primary: Extracted from JWT Claims via AuthSessionService.
/// Secondary: (If needed later) from /Auth/me via direct repository call.
class PermissionService extends GetxService {
  final AuthSessionService _sessionService;

  PermissionService(this._sessionService);

  final RxSet<String> _permissions = <String>{}.obs;
  final RxSet<String> _roles = <String>{}.obs;
  bool _isSessionLoaded = false;
  bool _isPlatformUser = false;

  /// Loads permissions and roles from the active session.
  /// Must be called explicitly on:
  /// - Login success
  /// - App boot (if valid token exists)
  /// - Silently after a successful refresh-token
  Future<void> loadFromSession() async {
    final perms = await _sessionService.permissions;
    final role = await _sessionService.userRole;

    _permissions.clear();
    _roles.clear();

    if (perms.isNotEmpty) {
      _permissions.addAll(perms.map((e) => e.toLowerCase()));
    }
    
    if (role != null && role.isNotEmpty) {
      // Future-proofing: If backend moves to multiple roles in JWT, 
      // this easily adapts. Currently _sessionService.userRole returns one.
      _roles.add(role.toLowerCase());
    }

    _isPlatformUser = await _sessionService.isPlatformUser;
    
    _isSessionLoaded = true;
  }

  /// Clears all stored permissions/roles. Called on logout.
  void clear() {
    _permissions.clear();
    _roles.clear();
    _isSessionLoaded = false;
    _isPlatformUser = false;
  }

  // ── Permission Checks ──────────────────────────────────────────────────────

  /// Checks if the user has the exact [permission].
  bool hasPermission(String permission) {
    if (isPlatformUser) return true;
    return _permissions.contains(permission.toLowerCase());
  }

  /// Checks if the user has AT LEAST ONE of the provided [permissions].
  bool hasAnyPermission(List<String> permissions) {
    if (isPlatformUser) return true;
    return permissions.any((p) => _permissions.contains(p.toLowerCase()));
  }

  /// Checks if the user has EVERY ONE of the provided [permissions].
  bool hasAllPermissions(List<String> permissions) {
    if (isPlatformUser) return true;
    if (permissions.isEmpty) return true;
    return permissions.every((p) => _permissions.contains(p.toLowerCase()));
  }

  // ── Role Checks (Informational Only) ───────────────────────────────────────

  /// Checks if the user has the exact [role].
  /// 
  /// **WARNING: Roles are for informational UI (like badges) and platform-level 
  /// checks only. Do not use this for tenant-level authorization logic.**
  bool hasRole(String role) {
    return _roles.contains(role.toLowerCase());
  }

  /// Checks if the user has AT LEAST ONE of the provided [roles].
  /// 
  /// **WARNING: Roles are for informational UI (like badges) and platform-level 
  /// checks only. Do not use this for tenant-level authorization logic.**
  bool hasAnyRole(List<String> roles) {
    return roles.any((r) => _roles.contains(r.toLowerCase()));
  }

  // ── Exposing state safely ──────────────────────────────────────────────────

  Set<String> get currentPermissions => Set.unmodifiable(_permissions);
  Set<String> get currentRoles => Set.unmodifiable(_roles);
  bool get isSessionLoaded => _isSessionLoaded;
  
  /// Synchronous check if the user is a platform authority (SuperAdmin).
  bool get isPlatformUser => _isPlatformUser || hasRole(AppRoles.superAdmin);
}
