import '../../domain/entities/subscription_status.dart';
import 'plan_model.dart';
import 'plugin_model.dart';

class SubscriptionStatusModel extends SubscriptionStatus {
  const SubscriptionStatusModel({
    required super.companyId,
    required super.status,
    super.currentPlan,
    required super.endDate,
    required super.daysRemaining,
    required super.activePlugins,
  });

  factory SubscriptionStatusModel.fromJson(Map<String, dynamic> json) {
    final rawParams = json['data'] ?? json;
    
    PlanModel? planModel;
    if (rawParams['plan'] != null) {
      planModel = PlanModel.fromJson(rawParams['plan']);
    } else if (rawParams['planName'] != null) {
      // Fallback for flat structure
      planModel = PlanModel(
        id: rawParams['planId']?.toString() ?? '',
        name: rawParams['planName'].toString(),
        displayName: rawParams['planName'].toString(),
        monthlyPrice: 0.0,
        annualPrice: 0.0,
        maxUsers: 0,
        maxBranches: 0,
      );
    }
    
    List<PluginModel> pluginsList = [];
    if (rawParams['plugins'] != null && rawParams['plugins'] is List) {
      pluginsList = (rawParams['plugins'] as List).map((p) => PluginModel.fromJson(p)).toList();
    }

    return SubscriptionStatusModel(
      companyId: rawParams['companyId']?.toString() ?? '',
      status: rawParams['status'] ?? 'Unknown',
      currentPlan: planModel,
      endDate: rawParams['endDate'] ?? '',
      daysRemaining: rawParams['daysRemaining'] ?? 0,
      activePlugins: pluginsList,
    );
  }
}
