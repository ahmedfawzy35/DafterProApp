import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dafter_pro_app/core/services/permission_service.dart';
import 'package:dafter_pro_app/core/widgets/permission_guard.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dafter_pro_app/core/services/auth_session_service.dart';

class MockAuthSessionService extends Mock implements AuthSessionService {}

void main() {
  late PermissionService service;
  late MockAuthSessionService mockSessionService;

  setUpAll(() {
    registerFallbackValue(<String>[]);
  });

  setUp(() {
    mockSessionService = MockAuthSessionService();
    // Default stubs
    when(() => mockSessionService.permissions).thenAnswer((_) async => []);
    when(() => mockSessionService.userRole).thenAnswer((_) async => null);

    service = PermissionService(mockSessionService);
    // Directly set internal permissions for testing via reflection or by loading from session
    // Since we need to test synchronous checks, we mock the session service and call loadFromSession
    Get.put<PermissionService>(service);
  });

  tearDown(() {
    Get.delete<PermissionService>();
    service.clear();
  });

  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: child),
    );
  }

  group('PermissionGuard Widget Tests', () {
    testWidgets('renders child when hasAnyPermission is met', (tester) async {
      when(() => mockSessionService.permissions).thenAnswer((_) async => ['PERM_A']);
      when(() => mockSessionService.userRole).thenAnswer((_) async => null);
      await service.loadFromSession();

      await tester.pumpWidget(
        buildTestableWidget(
          const PermissionGuard(
            hasAnyPermission: ['PERM_A'],
            child: Text('Authorized Content'),
          ),
        ),
      );

      expect(find.text('Authorized Content'), findsOneWidget);
    });

    testWidgets('renders fallback when hasAnyPermission is NOT met', (tester) async {
      when(() => mockSessionService.permissions).thenAnswer((_) async => ['PERM_OTHER']);
      when(() => mockSessionService.userRole).thenAnswer((_) async => null);
      await service.loadFromSession();

      await tester.pumpWidget(
        buildTestableWidget(
          const PermissionGuard(
            hasAnyPermission: ['PERM_A'],
            fallback: Text('Access Denied'),
            child: Text('Authorized Content'),
          ),
        ),
      );

      expect(find.text('Authorized Content'), findsNothing);
      expect(find.text('Access Denied'), findsOneWidget);
    });

    testWidgets('renders nothing by default if unauthorized and no fallback provided', (tester) async {
      when(() => mockSessionService.permissions).thenAnswer((_) async => []);
      when(() => mockSessionService.userRole).thenAnswer((_) async => 'User');
      await service.loadFromSession();

      await tester.pumpWidget(
        buildTestableWidget(
          const PermissionGuard(
            hasAnyPermission: ['Admin_Permission'],
            child: Text('Authorized Content'),
          ),
        ),
      );

      expect(find.text('Authorized Content'), findsNothing);
      expect(find.byType(SizedBox), findsOneWidget); // Default fallback is SizedBox.shrink()
    });

    testWidgets('evaluates permissions correctly (must pass if specified)', (tester) async {
      // Setup: user has PERM_B but NOT PERM_A
      when(() => mockSessionService.permissions).thenAnswer((_) async => ['PERM_B']);
      when(() => mockSessionService.userRole).thenAnswer((_) async => null);
      await service.loadFromSession();

      await tester.pumpWidget(
        buildTestableWidget(
          const PermissionGuard(
            hasAnyPermission: ['PERM_A'],
            fallback: Text('Fallback Content'),
            child: Text('Authorized Content'),
          ),
        ),
      );

      expect(find.text('Authorized Content'), findsNothing);
      expect(find.text('Fallback Content'), findsOneWidget);
    });
  });
}
