import 'package:get/get.dart';
import '../../domain/usecases/subscription_usecases.dart';
import '../controllers/subscriptions_controller.dart';
import '../../data/datasources/subscriptions_remote_data_source.dart';
import '../../data/repositories/subscriptions_repository_impl.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/api_handler.dart';
import '../../domain/repositories/subscriptions_repository.dart';

class SubscriptionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionsRemoteDataSource>(() => SubscriptionsRemoteDataSourceImpl(
          apiService: Get.find<ApiService>(),
          apiHandler: Get.find<ApiHandler>(),
        ));
    
    Get.lazyPut<ISubscriptionsRepository>(() => SubscriptionsRepositoryImpl(
          remoteDataSource: Get.find<SubscriptionsRemoteDataSource>(),
        ));

    Get.lazyPut(() => GetPlansUseCase(Get.find<ISubscriptionsRepository>()));
    Get.lazyPut(() => CreatePlanUseCase(Get.find<ISubscriptionsRepository>()));
    Get.lazyPut(() => GetPluginsUseCase(Get.find<ISubscriptionsRepository>()));
    Get.lazyPut(() => CreatePluginUseCase(Get.find<ISubscriptionsRepository>()));
    Get.lazyPut(() => GetCompanySubscriptionStatusUseCase(Get.find<ISubscriptionsRepository>()));
    Get.lazyPut(() => AssignSubscriptionUseCase(Get.find<ISubscriptionsRepository>()));

    Get.lazyPut(() => SubscriptionsController(
          getPlansUseCase: Get.find(),
          createPlanUseCase: Get.find(),
          getPluginsUseCase: Get.find(),
          createPluginUseCase: Get.find(),
        ));
  }
}
