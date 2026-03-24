class User {
  final int id;
  final String? email;
  final String? userName;
  final List<String>? roles;
  final int? companyId;

  // Convenience getters for backward-compat with UI
  String get fullName => userName ?? email ?? 'Unknown';
  String get role => roles?.isNotEmpty == true ? roles!.first : '';
  bool get isActive => true; // Swagger UserReadDto has no isActive field

  const User({
    required this.id,
    this.email,
    this.userName,
    this.roles,
    this.companyId,
  });

  User copyWith({
    int? id,
    String? email,
    String? userName,
    List<String>? roles,
    int? companyId,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      userName: userName ?? this.userName,
      roles: roles ?? this.roles,
      companyId: companyId ?? this.companyId,
    );
  }
}
