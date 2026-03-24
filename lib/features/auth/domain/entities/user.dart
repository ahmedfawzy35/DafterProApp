class User {
  final String id;
  final String email;
  final String name;
  final String role;
  final String? companyId;
  final String? branchId;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.companyId,
    this.branchId,
  });
}
