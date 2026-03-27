import '../../../subscriptions/domain/entities/company_operations_data.dart';
import '../../../../core/utils/date_formatter.dart';
import '../models/company_operations_view_model.dart';
import '../models/subscription_status_tone.dart';

/// Presentation mapper: converts [CompanyOperationsData] domain model
/// into [CompanyOperationsViewModel] for the UI layer.
/// Lives in the PRESENTATION layer — NOT in domain.
/// No Flutter/material.dart import — uses [SubscriptionStatusTone] instead of [Color].
class CompanyOperationsMapper {
  const CompanyOperationsMapper();

  static CompanyOperationsViewModel mapToView(CompanyOperationsData data) {
    return CompanyOperationsViewModel(
      planName: data.currentPlan?.name ?? 'No Plan',
      expiryLabel: DateFormatter.format(data.endDate),
      statusLabel: data.isActive
          ? (data.status.toLowerCase() == 'active' ? 'Active' : data.status)
          : 'Expired',
      statusTone: data.isActive
          ? SubscriptionStatusTone.active
          : SubscriptionStatusTone.expired,
      daysRemaining: data.daysRemaining,
      daysRemainingLabel: DateFormatter.daysLabel(data.daysRemaining),
      featureNames: data.activePlugins.map((p) => p.name).toList(),
      isActive: data.isActive,
    );
  }
}
