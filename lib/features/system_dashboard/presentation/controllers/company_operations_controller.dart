import 'package:get/get.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/constants/app_strings.dart';

class CompanyOperationsController extends GetxController {
  final Rxn<Company> company = Rxn<Company>();
  final subscriptionStatus = 'Unknown'.obs;
  final subscriptionPlanName = ''.obs;
  final subscriptionEndDate = ''.obs;
  final subscriptionDaysRemaining = 0.obs;

  // Users state - managed by UserController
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

  /// جلب حالة اشتراك الشركة من API باستخدام companyId
  Future<void> fetchSubscriptionStatus() async {
    final companyId = company.value?.id;
    if (companyId == null) return;

    isLoadingSubscriptions.value = true;
    try {
      final dioClient = Get.find<DioClient>();
      final apiHandler = Get.find<ApiHandler>();

      final result = await apiHandler.request<Map<String, dynamic>>(
        call: dioClient.dio.get('/api/v1/Company/$companyId/subscription'),
        converter: (data) => data is Map<String, dynamic> ? data : {},
      );

      subscriptionPlanName.value = result['planName'] ?? 'Unknown Plan';
      subscriptionEndDate.value = result['endDate'] != null
          ? _formatDate(result['endDate'].toString())
          : 'N/A';
      subscriptionDaysRemaining.value = result['daysRemaining'] ?? 0;
      final isActive = result['isActive'] == true;
      subscriptionStatus.value =
          isActive ? 'Active' : AppStrings.expired.tr;

      // Update subscriptions list for display
      subscriptions.assignAll([
        {
          'id': companyId,
          'planName': subscriptionPlanName.value,
          'endDate': subscriptionEndDate.value,
          'daysRemaining': subscriptionDaysRemaining.value,
          'isActive': isActive,
          'enabledFeatures': result['enabledFeatures'] ?? [],
        }
      ]);
    } catch (e) {
      subscriptionStatus.value = AppStrings.error.tr;
      Get.snackbar(
        AppStrings.error.tr,
        '${AppStrings.fetchSubscriptionFailed.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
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

  void showAddSubscriptionDialog() {
    Get.snackbar(
      AppStrings.comingSoon.tr,
      AppStrings.subscriptionPickerSoon.tr,
    );
  }

  void cancelSubscription(dynamic id) {
    final index = subscriptions.indexWhere((item) => item['id'] == id);
    if (index != -1) {
      var sub = Map<String, dynamic>.from(subscriptions[index]);
      sub['isActive'] = false;
      subscriptions[index] = sub;
      subscriptionStatus.value = AppStrings.expired.tr;
      Get.snackbar(
        AppStrings.success.tr,
        AppStrings.subscriptionCancelled.tr,
      );
    }
  }
}
