import 'package:get/get.dart';
import '../presentation/controllers/system_dashboard_controller.dart';
import '../presentation/controllers/system_companies_controller.dart';
import '../presentation/controllers/company_operations_controller.dart';
import '../../companies/data/datasources/companies_remote_data_source.dart';
import '../../companies/data/repositories/companies_repository_impl.dart';
import '../../companies/domain/repositories/companies_repository.dart';
import '../../companies/domain/usecases/company_usecases.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/api_handler.dart';
import '../../auth/data/datasources/auth_remote_data_source.dart';
import '../../auth/data/datasources/auth_local_data_source.dart';
import '../../auth/data/repositories/auth_repository_impl.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../subscriptions/presentation/bindings/subscriptions_binding.dart';
import '../../subscriptions/domain/usecases/get_company_operations_data_usecase.dart';
import '../../subscriptions/domain/usecases/get_subscription_form_details_usecase.dart';
import '../../users/bindings/user_binding.dart';


class SystemDashboardBinding extends Bindings {
  @override
  void dependencies() {
    // ── Auth ─────────────────────────────────────────────────────────────
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(apiService: Get.find(), apiHandler: Get.find()),
    );
    Get.lazyPut<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(tokenManager: Get.find(), cacheService: Get.find()),
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: Get.find(), localDataSource: Get.find()),
    );
    Get.lazyPut(() => GetCurrentUserUseCase(Get.find()));

    // ── Company Repository + UseCases ────────────────────────────────────
    Get.lazyPut<CompanyRemoteDataSource>(() => CompanyRemoteDataSourceImpl(
          apiService: Get.find<ApiService>(),
          apiHandler: Get.find<ApiHandler>(),
        ));
    Get.lazyPut<ICompanyRepository>(() => CompanyRepositoryImpl(
          remoteDataSource: Get.find<CompanyRemoteDataSource>(),
        ));
    Get.lazyPut(() => GetAllCompaniesUseCase(Get.find<ICompanyRepository>()));
    Get.lazyPut(() => CreateCompanyUseCase(Get.find<ICompanyRepository>()));
    Get.lazyPut(() => UpdateCompanyUseCase(Get.find<ICompanyRepository>()));
    Get.lazyPut(() => DeleteCompanyUseCase(Get.find<ICompanyRepository>()));

    // ── Subscriptions & Users dependencies ──────────────────────────────
    SubscriptionsBinding().dependencies();
    UserBinding().dependencies();

    // ── Subscription-specific UseCases & Mapper ───────────────────────────
    Get.lazyPut(() => GetCompanyOperationsDataUseCase(Get.find()));
    Get.lazyPut(() => GetSubscriptionFormDetailsUseCase(Get.find()));

    // ── Controllers ───────────────────────────────────────────────────────
    Get.lazyPut(
      () => SystemDashboardController(getCurrentUserUseCase: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => SystemCompaniesController(
        getAllCompanies: Get.find(),
        createCompany: Get.find(),
        updateCompany: Get.find(),
        deleteCompany: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => CompanyOperationsController(
        getOperationsData: Get.find(),
        getFormDetails: Get.find(),
        assignSubscription: Get.find(),
      ),
      fenix: true,
    );
  }
}
