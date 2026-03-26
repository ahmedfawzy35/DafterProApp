import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/permission_service.dart';

/// A reusable widget that conditionally renders its [child] based on the
/// synchronous permissions evaluated by [PermissionService].
///
/// Use exact constants from [AppPermissions] or [AppRoles].
/// If the current user does not meet the specified criteria, the [fallback]
/// widget is rendered (defaults to an empty [SizedBox]).
class PermissionGuard extends StatelessWidget {
  final List<String>? hasAnyPermission;
  final List<String>? hasAllPermissions;
  final Widget child;
  final Widget fallback;

  const PermissionGuard({
    super.key,
    this.hasAnyPermission,
    this.hasAllPermissions,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    // PermissionService is registered immediately after AuthSessionService globally.
    // It is safe to use Get.find() synchronously here.
    final service = Get.find<PermissionService>();

    bool authorized = true;

    // 2. Any Permission Check
    if (authorized && hasAnyPermission != null && hasAnyPermission!.isNotEmpty) {
      if (!service.hasAnyPermission(hasAnyPermission!)) {
        authorized = false;
      }
    }

    // 3. All Permissions Check
    if (authorized && hasAllPermissions != null && hasAllPermissions!.isNotEmpty) {
      if (!service.hasAllPermissions(hasAllPermissions!)) {
        authorized = false;
      }
    }

    return authorized ? child : fallback;
  }
}
