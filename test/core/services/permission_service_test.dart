import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dafter_pro_app/core/services/permission_service.dart';
import 'package:dafter_pro_app/core/services/auth_session_service.dart';
import 'package:dafter_pro_app/core/constants/app_permissions.dart';
import 'package:dafter_pro_app/core/constants/app_roles.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthSessionService extends Mock implements AuthSessionService {}

void main() {
  late PermissionService service;
  late MockAuthSessionService mockSessionService;

  setUp(() {
    mockSessionService = MockAuthSessionService();
    service = PermissionService(mockSessionService);
  });

  group('PermissionService - loadFromSession', () {
    test('should extract permissions and roles effectively', () async {
      when(() => mockSessionService.permissions)
          .thenAnswer((_) async => [AppPermissions.companiesCreate, 'ANOTHER_PERM']);
      when(() => mockSessionService.userRole)
          .thenAnswer((_) async => 'Admin');

      await service.loadFromSession();

      expect(service.currentPermissions,
          containsAll([AppPermissions.companiesCreate.toLowerCase(), 'another_perm']));
      expect(service.currentRoles, contains('admin'));
    });

    test('should handle null/empty roles and permissions safely', () async {
      when(() => mockSessionService.permissions).thenAnswer((_) async => []);
      when(() => mockSessionService.userRole).thenAnswer((_) async => null);

      await service.loadFromSession();

      expect(service.currentPermissions, isEmpty);
      expect(service.currentRoles, isEmpty);
    });
  });

  group('Permission Checks', () {
    setUp(() async {
      when(() => mockSessionService.permissions)
          .thenAnswer((_) async => [AppPermissions.usersCreate, AppPermissions.usersDelete]);
      when(() => mockSessionService.userRole).thenAnswer((_) async => null);
      await service.loadFromSession();
    });

    test('hasPermission performs case-insensitive exact check', () {
      expect(service.hasPermission(AppPermissions.usersCreate), isTrue);
      // Case insensitivity
      expect(service.hasPermission(AppPermissions.usersCreate.toUpperCase()), isTrue);
      expect(service.hasPermission(AppPermissions.usersUpdate), isFalse);
    });

    test('hasAnyPermission returns true if at least one matches', () {
      expect(service.hasAnyPermission([AppPermissions.usersCreate, AppPermissions.usersUpdate]), isTrue);
      expect(service.hasAnyPermission([AppPermissions.usersUpdate, AppPermissions.companiesView]), isFalse);
    });

    test('hasAllPermissions returns true only if all match', () {
      expect(service.hasAllPermissions([AppPermissions.usersCreate, AppPermissions.usersDelete]), isTrue);
      expect(service.hasAllPermissions([AppPermissions.usersCreate, AppPermissions.usersUpdate]), isFalse);
    });
  });

  group('Role Checks', () {
    setUp(() async {
      when(() => mockSessionService.permissions).thenAnswer((_) async => []);
      when(() => mockSessionService.userRole).thenAnswer((_) async => 'Admin');
      await service.loadFromSession();
    });

    test('hasRole performs case-insensitive check', () {
      expect(service.hasRole('Admin'), isTrue);
      expect(service.hasRole('ADMIN'), isTrue);
      expect(service.hasRole(AppRoles.superAdmin), isFalse);
    });

    test('hasAnyRole returns true if at least one matches', () {
      expect(service.hasAnyRole(['Admin', AppRoles.superAdmin]), isTrue);
      expect(service.hasAnyRole(['User', AppRoles.superAdmin]), isFalse);
    });
  });

  group('Lifecycle', () {
    test('clear() empties roles and permissions', () async {
      when(() => mockSessionService.permissions)
          .thenAnswer((_) async => [AppPermissions.companiesCreate]);
      when(() => mockSessionService.userRole).thenAnswer((_) async => 'Admin');
      
      await service.loadFromSession();
      expect(service.currentPermissions, isNotEmpty);
      expect(service.currentRoles, isNotEmpty);

      service.clear();

      expect(service.currentPermissions, isEmpty);
      expect(service.currentRoles, isEmpty);
    });
  });
}
