import '../entities/user.dart';

class UserModel extends User {
  // Original ID to support native ints or GUIDs from backend
  final dynamic originalId;
  final dynamic originalCompanyId;
  final dynamic originalBranchId;

  const UserModel({
    required super.id,
    required this.originalId,
    super.email,
    super.name,
    super.roles,
    super.companyId,
    this.originalCompanyId,
    super.branchId,
    this.originalBranchId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawCompanyId = json['companyId'];
    final rawBranchId = json['branchId'];
    
    // Support both 'name' and 'userName' from different APIs
    final nameVal = json['name'] ?? json['userName'];

    // Support both 'role' (String) and 'roles' (List)
    List<String>? rolesList;
    if (json['roles'] != null) {
      rolesList = (json['roles'] as List).map((e) => e.toString()).toList();
    } else if (json['role'] != null) {
      rolesList = [json['role'].toString()];
    }

    return UserModel(
      id: rawId?.toString() ?? '',
      originalId: rawId,
      email: json['email']?.toString(),
      name: nameVal?.toString(),
      roles: rolesList,
      companyId: rawCompanyId?.toString(),
      originalCompanyId: rawCompanyId,
      branchId: rawBranchId?.toString(),
      originalBranchId: rawBranchId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': originalId,
      'email': email,
      'name': name,
      'userName': name,
      'roles': roles,
      'role': role,
      'companyId': originalCompanyId,
      'branchId': originalBranchId,
    };
  }

  factory UserModel.fromEntity(User entity) {
    return UserModel(
      id: entity.id,
      originalId: int.tryParse(entity.id) ?? entity.id,
      email: entity.email,
      name: entity.name,
      roles: entity.roles,
      companyId: entity.companyId,
      originalCompanyId: entity.companyId != null ? (int.tryParse(entity.companyId!) ?? entity.companyId) : null,
      branchId: entity.branchId,
      originalBranchId: entity.branchId != null ? (int.tryParse(entity.branchId!) ?? entity.branchId) : null,
    );
  }

  User toEntity() {
    return User(
      id: id,
      email: email,
      name: name,
      roles: roles,
      companyId: companyId,
      branchId: branchId,
    );
  }
}
