import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dafter_pro_app/core/services/permission_service.dart';
import 'package:dafter_pro_app/routes/app_routes.dart';
import 'package:dafter_pro_app/routes/guards/guest_guard.dart';

// Mock class for PermissionService
class MockPermissionService extends GetxService with Mock implements PermissionService {}

void main() {
  late GuestGuard guestGuard;
  late MockPermissionService mockPermissionService;

  setUp(() {
    mockPermissionService = MockPermissionService();
    // Register the mock with GetX
    Get.put<PermissionService>(mockPermissionService);
    guestGuard = GuestGuard();
  });

  tearDown(() {
    Get.delete<PermissionService>(force: true);
  });

  group('GuestGuard', () {
    test('should return null (allow access) if user is not authenticated', () {
      // Arrange: Session is not loaded
      when(() => mockPermissionService.isSessionLoaded).thenReturn(false);

      // Act
      final result = guestGuard.redirect(Routes.LOGIN);

      // Assert: Null means the user is allowed to proceed to the LOGIN page
      expect(result, isNull);
    });

    test('should redirect to SYSTEM_DASHBOARD if authenticated user is SuperAdmin', () {
      // Arrange: Session loaded, user is SuperAdmin
      when(() => mockPermissionService.isSessionLoaded).thenReturn(true);
      when(() => mockPermissionService.hasRole('SuperAdmin')).thenReturn(true);

      // Act
      final result = guestGuard.redirect(Routes.LOGIN);

      // Assert
      expect(result, isNotNull);
      expect(result!.name, equals(Routes.SYSTEM_DASHBOARD));
    });

    test('should redirect to HOME if authenticated user is a standard tenant user', () {
      // Arrange: Session loaded, user is NOT SuperAdmin
      when(() => mockPermissionService.isSessionLoaded).thenReturn(true);
      when(() => mockPermissionService.hasRole('SuperAdmin')).thenReturn(false);

      // Act
      final result = guestGuard.redirect(Routes.LOGIN);

      // Assert
      expect(result, isNotNull);
      expect(result!.name, equals(Routes.HOME));
    });
  });
}
