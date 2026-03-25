class Plan {
  final String id;
  final String name;
  final String displayName;
  final double monthlyPrice;
  final double annualPrice;
  final int maxUsers;
  final int maxBranches;

  const Plan({
    this.id = '',
    required this.name,
    required this.displayName,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.maxUsers,
    required this.maxBranches,
  });
}
