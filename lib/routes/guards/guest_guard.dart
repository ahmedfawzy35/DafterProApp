import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/permission_service.dart';
import '../app_routes.dart';

/// Prevents authenticated users from accessing the Login page.
/// Redirects them to their respective dashboard instead.
class GuestGuard extends GetMiddleware {
  @override
  int? get priority => 0;

  @override
  RouteSettings? redirect(String? route) {
    final permissionService = Get.find<PermissionService>();

    if (permissionService.isSessionLoaded) {
      // User is already authenticated.
      // We must synchronously decide where to safely land them.
      // Since isPlatformUser check is async in AuthSessionService, we can 
      // check the loaded roles in PermissionService to determine if they are platform users.
      // A more robust UI approach is just sending them to HOME. If they are a super admin,
      // Home will handle them or they can naturally navigate to system dashboard.
      // However, per requirements, we will route Super Admin to SYSTEM_DASHBOARD.
      
      final isSuperAdmin = permissionService.hasRole('SuperAdmin');
      
      return RouteSettings(
        name: isSuperAdmin ? Routes.SYSTEM_DASHBOARD : Routes.HOME,
      );
    }

    return null; // Let them visit Login
  }
}
