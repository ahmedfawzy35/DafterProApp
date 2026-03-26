import 'package:get/get.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/plugin_entity.dart';
import '../../domain/usecases/subscription_usecases.dart';
import '../../../../core/utils/error_handler.dart';

class SubscriptionsController extends GetxController {
  final GetPlansUseCase getPlansUseCase;
  final CreatePlanUseCase createPlanUseCase;
  final GetPluginsUseCase getPluginsUseCase;
  final CreatePluginUseCase createPluginUseCase;

  SubscriptionsController({
    required this.getPlansUseCase,
    required this.createPlanUseCase,
    required this.getPluginsUseCase,
    required this.createPluginUseCase,
  });

  final plans = <Plan>[].obs;
  final plugins = <PluginEntity>[].obs;
  
  final isLoadingPlans = false.obs;
  final isLoadingPlugins = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPlans();
    fetchPlugins();
  }

  Future<void> fetchPlans() async {
    isLoadingPlans.value = true;
    final result = await getPlansUseCase();
    result.fold(
      (failure) => ErrorHandler.show(failure),
      (data) => plans.assignAll(data),
    );
    isLoadingPlans.value = false;
  }

  Future<void> createPlan({
    required String name,
    required String displayName,
    required double monthlyPrice,
    required double annualPrice,
    required int maxUsers,
    required int maxBranches,
  }) async {
    final result = await createPlanUseCase(Plan(
      name: name,
      displayName: displayName,
      monthlyPrice: monthlyPrice,
      annualPrice: annualPrice,
      maxUsers: maxUsers,
      maxBranches: maxBranches,
    ));
    result.fold(
      (failure) => ErrorHandler.show(failure),
      (newPlan) {
        plans.add(newPlan);
        Get.back(); // close dialog
        Get.snackbar('Success', 'Plan created successfully');
      },
    );
  }

  Future<void> fetchPlugins() async {
    isLoadingPlugins.value = true;
    final result = await getPluginsUseCase();
    result.fold(
      (failure) => ErrorHandler.show(failure),
      (data) => plugins.assignAll(data),
    );
    isLoadingPlugins.value = false;
  }

  Future<void> createPlugin(String name, double price) async {
    final result = await createPluginUseCase(PluginEntity(id: '', name: name, price: price));
    result.fold(
      (failure) => ErrorHandler.show(failure),
      (newPlugin) {
        plugins.add(newPlugin);
        Get.back(); // close dialog
        Get.snackbar('Success', 'Plugin created successfully');
      },
    );
  }
}
