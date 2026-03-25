import 'package:get/get.dart';
import '../presentation/controllers/system_dashboard_controller.dart';
import '../presentation/controllers/system_companies_controller.dart';
import '../presentation/controllers/company_operations_controller.dart';
import '../../companies/data/datasources/companies_remote_data_source.dart';
import '../../companies/data/repositories/companies_repository_impl.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_handler.dart';

import '../../auth/data/datasources/auth_remote_data_source.dart';
import '../../auth/data/datasources/auth_local_data_source.dart';
import '../../auth/data/repositories/auth_repository_impl.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../subscriptions/presentation/bindings/subscriptions_binding.dart';

class SystemDashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(dioClient: Get.find(), apiHandler: Get.find()));
      Get.lazyPut<AuthLocalDataSource>(() => AuthLocalDataSourceImpl(secureStorage: Get.find(), cacheService: Get.find()));
      Get.lazyPut<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: Get.find(), localDataSource: Get.find()));
      Get.lazyPut(() => GetCurrentUserUseCase(Get.find()));
    }

    Get.lazyPut(() => SystemDashboardController(getCurrentUserUseCase: Get.find()));
    Get.lazyPut(() => SystemCompaniesController(
          repository: CompanyRepositoryImpl(
            remoteDataSource: CompanyRemoteDataSourceImpl(
              dioClient: Get.find<DioClient>(),
              apiHandler: Get.find<ApiHandler>(),
            ),
          ),
        ));
    Get.lazyPut(() => CompanyOperationsController(), fenix: true);
    
    // Inject Subscriptions Dependencies
    SubscriptionsBinding().dependencies();
  }
}
