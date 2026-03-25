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
import '../features/system_dashboard/presentation/controllers/company_operations_controller.dart';
import '../features/subscriptions/presentation/bindings/subscriptions_binding.dart';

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
    ),
    GetPage(
      name: Routes.COMPANY,
      page: () => const CompanyScreen(),
      binding: CompanyBinding(),
    ),
    GetPage(
      name: Routes.COMPANY_FORM,
      page: () => const CompanyFormScreen(),
    ),
    GetPage(
      name: Routes.SYSTEM_DASHBOARD,
      page: () => const SystemDashboardScreen(),
      binding: SystemDashboardBinding(),
    ),
    GetPage(
      name: Routes.SYSTEM_COMPANY_FORM,
      page: () => const SystemCompanyFormScreen(),
    ),
    GetPage(
      name: Routes.SYSTEM_COMPANY_OPERATIONS,
      page: () => const SystemCompanyOperationsScreen(),
      binding: BindingsBuilder(() {
        UserBinding().dependencies();
        SubscriptionsBinding().dependencies();
        Get.lazyPut(() => CompanyOperationsController(), fenix: true);
      }),
    ),
    GetPage(
      name: Routes.USERS_LIST,
      page: () => const UsersListScreen(),
      binding: UserBinding(),
    ),
    GetPage(
      name: Routes.USER_FORM,
      page: () => const UserFormScreen(),
      binding: UserBinding(),
    ),
    GetPage(
      name: Routes.USER_PERMISSIONS,
      page: () => const PermissionsScreen(),
      binding: UserBinding(),
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
  ];
}
