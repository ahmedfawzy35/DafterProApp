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
    Get.lazyPut<SubscriptionsRemoteDataSource>(
      () => SubscriptionsRemoteDataSourceImpl(
        apiService: Get.find<ApiService>(),
        apiHandler: Get.find<ApiHandler>(),
      ),
      fenix: true,
    );

    Get.lazyPut<ISubscriptionsRepository>(
      () => SubscriptionsRepositoryImpl(
        remoteDataSource: Get.find<SubscriptionsRemoteDataSource>(),
      ),
      fenix: true,
    );

    Get.lazyPut(() => GetPlansUseCase(Get.find<ISubscriptionsRepository>()),
        fenix: true);
    Get.lazyPut(() => CreatePlanUseCase(Get.find<ISubscriptionsRepository>()),
        fenix: true);
    Get.lazyPut(() => GetPluginsUseCase(Get.find<ISubscriptionsRepository>()),
        fenix: true);
    Get.lazyPut(() => CreatePluginUseCase(Get.find<ISubscriptionsRepository>()),
        fenix: true);
    Get.lazyPut(
        () => GetCompanySubscriptionStatusUseCase(
            Get.find<ISubscriptionsRepository>()),
        fenix: true);
    Get.lazyPut(() => AssignSubscriptionUseCase(Get.find<ISubscriptionsRepository>()),
        fenix: true);

    Get.lazyPut(
      () => SubscriptionsController(
        getPlansUseCase: Get.find(),
        createPlanUseCase: Get.find(),
        getPluginsUseCase: Get.find(),
        createPluginUseCase: Get.find(),
      ),
      fenix: true,
    );
  }
}
