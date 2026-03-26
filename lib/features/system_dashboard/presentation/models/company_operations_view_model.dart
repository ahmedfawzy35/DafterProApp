import 'subscription_status_tone.dart';

/// UI-ready presentation model for the Company Operations screen.
/// Lives in the PRESENTATION layer — NOT in domain.
/// Contains ONLY formatted strings and semantic tokens — zero raw domain data.
class CompanyOperationsViewModel {
  final String planName;
  final String expiryLabel;
  final String statusLabel;
  final SubscriptionStatusTone statusTone;
  final int daysRemaining;
  final String daysRemainingLabel;
  final List<String> featureNames;
  final bool isActive;

  const CompanyOperationsViewModel({
    required this.planName,
    required this.expiryLabel,
    required this.statusLabel,
    required this.statusTone,
    required this.daysRemaining,
    required this.daysRemainingLabel,
    required this.featureNames,
    required this.isActive,
  });
}
