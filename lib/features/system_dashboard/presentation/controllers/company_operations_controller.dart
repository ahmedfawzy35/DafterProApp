import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../subscriptions/domain/usecases/subscription_usecases.dart';
import '../../../subscriptions/domain/entities/plan.dart';
import '../../../subscriptions/domain/entities/plugin_entity.dart';

class CompanyOperationsController extends GetxController {
  final Rxn<Company> company = Rxn<Company>();
  final subscriptionStatus = 'Unknown'.obs;
  final subscriptionPlanName = ''.obs;
  final subscriptionEndDate = ''.obs;
  final subscriptionDaysRemaining = 0.obs;

  // Users state
  final isLoadingUsers = false.obs;

  // Subscriptions state
  final isLoadingSubscriptions = false.obs;
  final subscriptions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments['company'] != null) {
      company.value = Get.arguments['company'] as Company;
      fetchCompanyDetails();
    }
  }

  Future<void> fetchCompanyDetails() async {
    await fetchSubscriptionStatus();
  }

  /// Fetch company subscription status from API using GetCompanySubscriptionStatusUseCase
  Future<void> fetchSubscriptionStatus() async {
    final companyId = company.value?.id;
    if (companyId == null) return;

    isLoadingSubscriptions.value = true;
    
    try {
      final getStatusUseCase = Get.find<GetCompanySubscriptionStatusUseCase>();
      final result = await getStatusUseCase(companyId.toString());
      
      result.fold(
        (failure) {
          subscriptionStatus.value = AppStrings.error.tr;
          Get.snackbar(AppStrings.error.tr, failure.message);
        },
        (statusData) {
          subscriptionPlanName.value = statusData.currentPlan?.name ?? 'Unknown Plan';
          subscriptionEndDate.value = _formatDate(statusData.endDate);
          
          subscriptionDaysRemaining.value = statusData.daysRemaining;
          
          final isActive = statusData.status.toLowerCase() == 'active';
          subscriptionStatus.value = isActive ? 'Active' : AppStrings.expired.tr;

          // Update subscriptions list for display
          subscriptions.assignAll([{
            'id': companyId,
            'planName': subscriptionPlanName.value,
            'endDate': subscriptionEndDate.value,
            'daysRemaining': subscriptionDaysRemaining.value,
            'isActive': isActive,
            'enabledFeatures': statusData.activePlugins.map((p) => p.name).toList(),
          }]);
        }
      );
    } catch (e) {
      subscriptionStatus.value = AppStrings.error.tr;
      Get.snackbar(AppStrings.error.tr, 'Failed to fetch status: $e');
    } finally {
      isLoadingSubscriptions.value = false;
    }
  }

  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoDate;
    }
  }

  Future<void> showAddSubscriptionDialog() async {
    final companyId = company.value?.id.toString();
    if (companyId == null) return;

    Get.dialog(const Center(child: CircularProgressIndicator()));

    final plansResult = await Get.find<GetPlansUseCase>()();
    final pluginsResult = await Get.find<GetPluginsUseCase>()();
    Get.back(); // close loader
    
    List<Plan> availablePlans = [];
    List<PluginEntity> availablePlugins = [];

    plansResult.fold((l) => null, (r) => availablePlans = r);
    pluginsResult.fold((l) => null, (r) => availablePlugins = r);

    if (availablePlans.isEmpty) {
      Get.snackbar('Error', 'No plans available to assign.');
      return;
    }

    Plan? selectedPlan = availablePlans.first;
    List<String> selectedPluginIds = [];

    Get.dialog(
      AlertDialog(
        title: Text('Assign Subscription to ${company.value?.name}'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Text('Select Plan:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<Plan>(
                    isExpanded: true,
                    value: selectedPlan,
                    items: availablePlans.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} - \$${p.monthlyPrice}/mo'))).toList(),
                    onChanged: (val) => setState(() => selectedPlan = val),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Plugins:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...availablePlugins.map((plugin) => CheckboxListTile(
                    title: Text('${plugin.name} (+\$${plugin.price})'),
                    value: selectedPluginIds.contains(plugin.id),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          selectedPluginIds.add(plugin.id);
                        } else {
                          selectedPluginIds.remove(plugin.id);
                        }
                      });
                    },
                  )),
                ],
              ),
            );
          }
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // close dialog
              final assignUseCase = Get.find<AssignSubscriptionUseCase>();
              final assignResult = await assignUseCase(
                companyId,
                selectedPlan!.id,
                selectedPluginIds,
              );
              assignResult.fold(
                (failure) => Get.snackbar('Error', failure.message),
                (_) {
                  Get.snackbar('Success', 'Subscription assigned successfully!');
                  fetchSubscriptionStatus(); // refresh dashboard
                }
              );
            },
            child: const Text('Assign'),
          ),
        ],
      )
    );
  }

  void cancelSubscription(dynamic id) {
    // Left as mock placeholder since there isn't an explicit endpoint for it
    final index = subscriptions.indexWhere((item) => item['id'] == id);
    if (index != -1) {
      var sub = Map<String, dynamic>.from(subscriptions[index]);
      sub['isActive'] = false;
      subscriptions[index] = sub;
      subscriptionStatus.value = AppStrings.expired.tr;
      Get.snackbar(AppStrings.success.tr, AppStrings.subscriptionCancelled.tr);
    }
  }
}
