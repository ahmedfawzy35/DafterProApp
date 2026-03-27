import 'package:get/get.dart';
import 'app_routes.dart';
import '../bindings/auth_binding.dart';
import '../features/auth/bindings/splash_binding.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/companies/presentation/screens/company_screen.dart';
import '../features/companies/presentation/screens/company_form_screen.dart';
import '../features/companies/bindings/company_binding.dart';
import '../features/system_dashboard/presentation/screens/system_dashboard_screen.dart';
import '../features/system_dashboard/bindings/system_dashboard_binding.dart';
import '../features/system_dashboard/presentation/screens/system_company_form_screen.dart';
import '../features/system_dashboard/presentation/screens/system_company_operations_screen.dart';
import '../features/users/bindings/user_binding.dart';
import '../features/users/presentation/screens/users_list_screen.dart';
import '../features/users/presentation/screens/user_form_screen.dart';
import '../features/users/presentation/screens/permissions_screen.dart';
import '../features/branches/bindings/branches_binding.dart';
import '../features/branches/presentation/screens/branches_list_screen.dart';
import '../features/branches/presentation/screens/branch_form_screen.dart';
import '../../core/constants/app_permissions.dart';
import 'guards/auth_guard.dart';
import 'guards/guest_guard.dart';
import 'guards/permission_route_guard.dart';
import 'guards/platform_guard.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => const CompanyScreen(),
      binding: CompanyBinding(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: Routes.COMPANY,
      page: () => const CompanyScreen(),
      binding: CompanyBinding(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: Routes.COMPANY_FORM,
      page: () => const CompanyFormScreen(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: Routes.SYSTEM_DASHBOARD,
      page: () => const SystemDashboardScreen(),
      binding: SystemDashboardBinding(),
      middlewares: [AuthGuard(), PlatformGuard()],
    ),
    GetPage(
      name: Routes.SYSTEM_COMPANY_FORM,
      page: () => const SystemCompanyFormScreen(),
      middlewares: [AuthGuard(), PlatformGuard()],
    ),
    GetPage(
      name: Routes.SYSTEM_COMPANY_OPERATIONS,
      page: () => const SystemCompanyOperationsScreen(),
      binding: SystemDashboardBinding(),
      middlewares: [AuthGuard(), PlatformGuard()],
    ),
    GetPage(
      name: Routes.USERS_LIST,
      page: () => const UsersListScreen(),
      binding: UserBinding(),
      // Assuming 'ViewUsers' is the required permission 
      middlewares: [
        AuthGuard(),
        PermissionRouteGuard(requiredPermissions: const ['ViewUsers']),
      ],
    ),
    GetPage(
      name: Routes.USER_FORM,
      page: () => const UserFormScreen(),
      binding: UserBinding(),
      middlewares: [
        AuthGuard(),
        PermissionRouteGuard(
            requiredPermissions: const ['AddUsers', 'EditUsers'],
            requireAll: false),
      ],
    ),
    GetPage(
      name: Routes.USER_PERMISSIONS,
      page: () => const PermissionsScreen(),
      binding: UserBinding(),
      middlewares: [
        AuthGuard(),
        PermissionRouteGuard(requiredPermissions: const ['EditUserPermissions']),
      ],
    ),
    GetPage(
      name: Routes.BRANCHES_LIST,
      page: () => const BranchesListScreen(),
      binding: BranchesBinding(),
      middlewares: [
        AuthGuard(),
        PermissionRouteGuard(requiredPermissions: const [AppPermissions.settingsBranches]),
      ],
    ),
    GetPage(
      name: Routes.BRANCH_FORM,
      page: () => const BranchFormScreen(),
      binding: BranchesBinding(),
      middlewares: [
        AuthGuard(),
        PermissionRouteGuard(requiredPermissions: const [AppPermissions.settingsBranches]),
      ],
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
      middlewares: [GuestGuard()],
    ),
  ];
}
