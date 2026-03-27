import 'plan.dart';
import 'plugin_entity.dart';
import 'subscription_status.dart';

/// Pure domain data holder for the Company Operations view.
/// Contains ZERO UI-specific formatting or labels.
class CompanyOperationsData {
  final String companyId;
  final String status;
  final Plan? currentPlan;
  final DateTime endDate;
  final int daysRemaining;
  final List<PluginEntity> activePlugins;
  final bool isActive;

  const CompanyOperationsData({
    required this.companyId,
    required this.status,
    this.currentPlan,
    required this.endDate,
    required this.daysRemaining,
    required this.activePlugins,
    required this.isActive,
  });

  /// Logic for determining "active" state belongs in the Domain layer,
  /// but the "Active" vs "Expired" labels belong in the Mapper.
  factory CompanyOperationsData.fromStatus(SubscriptionStatus status) {
    return CompanyOperationsData(
      companyId: status.companyId,
      status: status.status,
      currentPlan: status.currentPlan,
      endDate: DateTime.tryParse(status.endDate) ?? DateTime.now(),
      daysRemaining: status.daysRemaining,
      activePlugins: status.activePlugins,
      isActive: status.status.toLowerCase() == 'active' || status.daysRemaining > 0,
    );
  }
}
