import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/permission_service.dart';
import '../app_routes.dart';

/// Guards standard tenant feature routes based on specific backend permissions.
class PermissionRouteGuard extends GetMiddleware {
  final List<String> requiredPermissions;
  final bool requireAll;

  PermissionRouteGuard({
    required this.requiredPermissions,
    this.requireAll = false,
  });

  // Priority 1 ensures this runs AFTER AuthGuard
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final permissionService = Get.find<PermissionService>();

    if (!permissionService.isSessionLoaded) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    // Platform user overriding standard routes is generally allowed, but per 
    // strictly enforced requirements, tenant routes require specific permissions.
    // If we want a SuperAdmin to bypass tenant checks, we could check here. 
    // We will evaluate standard permission grants strictly inside permissionService.
    
    bool hasAccess;
    if (requireAll) {
      hasAccess = permissionService.hasAllPermissions(requiredPermissions);
    } else {
      hasAccess = permissionService.hasAnyPermission(requiredPermissions);
    }

    if (!hasAccess) {
      // Safe fallback strategy for tenant user lacking permission
      return const RouteSettings(name: Routes.COMPANY); // Or HOME if appropriate
    }

    return null; // Authorized
  }
}
