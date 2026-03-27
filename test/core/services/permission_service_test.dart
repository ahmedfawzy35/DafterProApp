import 'package:flutter_test/flutter_test.dart';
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
    
    // Default mock for sessions
    when(() => mockSessionService.isPlatformUser).thenAnswer((_) async => false);
  });

  group('PermissionService - loadFromSession', () {
    test('should extract permissions and roles effectively', () async {
      when(() => mockSessionService.permissions)
          .thenAnswer((_) async => [AppPermissions.platformCompaniesManage, 'ANOTHER_PERM']);
      when(() => mockSessionService.userRole)
          .thenAnswer((_) async => 'Admin');

      await service.loadFromSession();

      expect(service.currentPermissions,
          containsAll([AppPermissions.platformCompaniesManage.toLowerCase(), 'another_perm']));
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
          .thenAnswer((_) async => [AppPermissions.employeesCreate, AppPermissions.employeesDelete]);
      when(() => mockSessionService.userRole).thenAnswer((_) async => null);
      await service.loadFromSession();
    });

    test('hasPermission performs case-insensitive exact check', () {
      expect(service.hasPermission(AppPermissions.employeesCreate), isTrue);
      // Case insensitivity
      expect(service.hasPermission(AppPermissions.employeesCreate.toUpperCase()), isTrue);
      expect(service.hasPermission(AppPermissions.employeesEdit), isFalse);
    });

    test('hasAnyPermission returns true if at least one matches', () {
      expect(service.hasAnyPermission([AppPermissions.employeesCreate, AppPermissions.employeesEdit]), isTrue);
      expect(service.hasAnyPermission([AppPermissions.employeesEdit, AppPermissions.platformCompaniesView]), isFalse);
    });

    test('hasAllPermissions returns true only if all match', () {
      expect(service.hasAllPermissions([AppPermissions.employeesCreate, AppPermissions.employeesDelete]), isTrue);
      expect(service.hasAllPermissions([AppPermissions.employeesCreate, AppPermissions.employeesEdit]), isFalse);
    });
  });

  group('Platform Authority Bypass', () {
    test('isPlatformUser should bypass all permission checks', () async {
      // Setup a platform user with NO permissions
      when(() => mockSessionService.isPlatformUser).thenAnswer((_) async => true);
      when(() => mockSessionService.permissions).thenAnswer((_) async => []);
      when(() => mockSessionService.userRole).thenAnswer((_) async => AppRoles.superAdmin);
      
      await service.loadFromSession();
      
      expect(service.isPlatformUser, isTrue);
      // Should return true even if permission set is empty
      expect(service.hasPermission('ANY_RANDOM_PERMISSION'), isTrue);
      expect(service.hasAnyPermission(['a', 'b', 'c']), isTrue);
      expect(service.hasAllPermissions(['x', 'y']), isTrue);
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
          .thenAnswer((_) async => [AppPermissions.platformCompaniesManage]);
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
