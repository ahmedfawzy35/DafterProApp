import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    super.email,
    super.userName,
    super.roles,
    super.companyId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      email: json['email'],
      userName: json['userName'],
      roles: json['roles'] != null
          ? List<String>.from(json['roles'])
          : null,
      companyId: json['companyId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'userName': userName,
      'roles': roles,
      'companyId': companyId,
    };
  }

  factory UserModel.fromEntity(User entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      userName: entity.userName,
      roles: entity.roles,
      companyId: entity.companyId,
    );
  }
}
