import 'plan.dart';
import 'plugin_entity.dart';

class SubscriptionStatus {
  final String companyId;
  final String status;
  final Plan? currentPlan;
  final String endDate;
  final int daysRemaining;
  final List<PluginEntity> activePlugins;

  const SubscriptionStatus({
    required this.companyId,
    required this.status,
    this.currentPlan,
    required this.endDate,
    required this.daysRemaining,
    required this.activePlugins,
  });
}
