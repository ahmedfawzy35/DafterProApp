import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/permission_service.dart';
import '../app_routes.dart';

/// Guards routes that require strict system administration access.
/// Requires an active session and the SuperAdmin role authority.
class PlatformGuard extends GetMiddleware {
  // Priority 1 ensures this runs AFTER AuthGuard
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final permissionService = Get.find<PermissionService>();

    // If session is completely missing, fallback gracefully (AuthGuard usually catches this first)
    if (!permissionService.isSessionLoaded) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    // Use the unified platform user check from PermissionService
    if (!permissionService.isPlatformUser) {
      // Prevent standard tenant users or unauthorized platform users
      // from entering platform routes. Redirect to the safe HOME route.
      return const RouteSettings(name: Routes.HOME);
    }

    return null; // Authorized
  }
}
