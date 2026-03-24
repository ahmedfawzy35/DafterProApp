typedef UserId = String;

class User {
  final UserId id;
  final String? email;
  final String? name; // Can be used for 'name' or 'userName'
  final List<String>? roles;
  final String? companyId;
  final String? branchId;

  // Compatibility getters
  String get userName => name ?? '';
  String get fullName => name ?? email ?? 'Unknown';
  String get role => roles?.isNotEmpty == true ? roles!.first : '';
  bool get isActive => true;

  const User({
    required this.id,
    this.email,
    this.name,
    this.roles,
    this.companyId,
    this.branchId,
  });

  User copyWith({
    UserId? id,
    String? email,
    String? name,
    List<String>? roles,
    String? companyId,
    String? branchId,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      roles: roles ?? this.roles,
      companyId: companyId ?? this.companyId,
      branchId: branchId ?? this.branchId,
    );
  }
}
