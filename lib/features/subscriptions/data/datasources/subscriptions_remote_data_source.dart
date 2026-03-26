import 'package:dartz/dartz.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/api_service.dart';
import '../models/plan_model.dart';
import '../models/plugin_model.dart';
import '../models/subscription_status_model.dart';

abstract class SubscriptionsRemoteDataSource {
  Future<List<PlanModel>> getPlans();
  Future<PlanModel> createPlan(PlanModel plan);
  Future<List<PluginModel>> getPlugins();
  Future<PluginModel> createPlugin(PluginModel plugin);
  Future<SubscriptionStatusModel> getCompanySubscriptionStatus(String companyId);
  Future<Unit> assignSubscriptionToCompany(String companyId, String planId, List<String> pluginIds);
}

class SubscriptionsRemoteDataSourceImpl implements SubscriptionsRemoteDataSource {
  final ApiService apiService;
  final ApiHandler apiHandler;

  SubscriptionsRemoteDataSourceImpl({
    required this.apiService,
    required this.apiHandler,
  });

  @override
  Future<List<PlanModel>> getPlans() async {
    return await apiHandler.request<List<PlanModel>>(
      call: apiService.get('/api/v1/Plans'),
      converter: (data) {
        final list = (data is Map && data['data'] != null) ? data['data'] : data;
        if (list is List) return list.map((item) => PlanModel.fromJson(item)).toList();
        return [];
      },
    );
  }

  @override
  Future<PlanModel> createPlan(PlanModel plan) async {
    return await apiHandler.request<PlanModel>(
      call: apiService.post('/api/v1/Plans', data: plan.toJson()),
      converter: (data) => PlanModel.fromJson(data is Map && data['data'] != null ? data['data'] : data),
    );
  }

  @override
  Future<List<PluginModel>> getPlugins() async {
    return await apiHandler.request<List<PluginModel>>(
      call: apiService.get('/api/v1/Plugins'),
      converter: (data) {
        final list = (data is Map && data['data'] != null) ? data['data'] : data;
        if (list is List) return list.map((item) => PluginModel.fromJson(item)).toList();
        return [];
      },
    );
  }

  @override
  Future<PluginModel> createPlugin(PluginModel plugin) async {
    return await apiHandler.request<PluginModel>(
      call: apiService.post('/api/v1/Plugins', data: plugin.toJson()),
      converter: (data) => PluginModel.fromJson(data is Map && data['data'] != null ? data['data'] : data),
    );
  }

  @override
  Future<SubscriptionStatusModel> getCompanySubscriptionStatus(String companyId) async {
    return await apiHandler.request<SubscriptionStatusModel>(
      call: apiService.get('/api/v1/Subscriptions/$companyId/status'),
      converter: (data) => SubscriptionStatusModel.fromJson(data),
    );
  }

  @override
  Future<Unit> assignSubscriptionToCompany(String companyId, String planId, List<String> pluginIds) async {
    await apiHandler.request<String>(
      call: apiService.post('/api/v1/Subscriptions', data: {
        'companyId': companyId,
        'planId': planId,
        'pluginIds': pluginIds,
      }),
      converter: (data) => '',
    );
    return unit;
  }
}
