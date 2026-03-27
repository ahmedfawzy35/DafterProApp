import '../../domain/entities/plan.dart';

class PlanModel extends Plan {
  const PlanModel({
    super.id,
    required super.name,
    required super.displayName,
    required super.monthlyPrice,
    required super.annualPrice,
    required super.maxUsers,
    required super.maxBranches,
  });

  factory PlanModel.fromEntity(Plan plan) {
    return PlanModel(
      id: plan.id,
      name: plan.name,
      displayName: plan.displayName,
      monthlyPrice: plan.monthlyPrice,
      annualPrice: plan.annualPrice,
      maxUsers: plan.maxUsers,
      maxBranches: plan.maxBranches,
    );
  }

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id']?.toString() ?? '',
      name: (json['name'] ?? json['planName'])?.toString() ?? '',
      displayName: (json['displayName'] ?? json['planName'] ?? json['name'])?.toString() ?? '',
      monthlyPrice: (json['monthlyPrice'] as num?)?.toDouble() ?? 0.0,
      annualPrice: (json['annualPrice'] as num?)?.toDouble() ?? 0.0,
      maxUsers: json['maxUsers'] as int? ?? 0,
      maxBranches: json['maxBranches'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'displayName': displayName,
      'monthlyPrice': monthlyPrice,
      'annualPrice': annualPrice,
      'maxUsers': maxUsers,
      'maxBranches': maxBranches,
    };
  }
}
