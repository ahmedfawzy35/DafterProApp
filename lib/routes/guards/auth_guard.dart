import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/permission_service.dart';
import '../app_routes.dart';

/// Intercepts navigation to ensure the user is authenticated.
/// If the session is not loaded (user unauthenticated), redirects to Login.
class AuthGuard extends GetMiddleware {
  // Priority 0 ensures AuthGuard runs before any permission guards.
  @override
  int? get priority => 0;

  @override
  RouteSettings? redirect(String? route) {
    // We rely on PermissionService.isSessionLoaded as the synchronous 
    // indicator of an active, validated session.
    final permissionService = Get.find<PermissionService>();

    if (!permissionService.isSessionLoaded) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    return null; // Proceed normally
  }
}
