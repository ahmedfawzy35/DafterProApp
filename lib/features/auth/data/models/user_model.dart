import '../../domain/entities/user.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String role;
  final String? companyId;
  final String? branchId;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.companyId,
    this.branchId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      companyId: json['companyId']?.toString(),
      branchId: json['branchId']?.toString(),
    );
  }

  User toEntity() {
    return User(
      id: id,
      email: email,
      name: name,
      role: role,
      companyId: companyId,
      branchId: branchId,
    );
  }
}
