import '../../domain/entities/branch.dart';

class BranchModel {
  final int id;
  final String? name;
  final String? address;
  final String? phone;
  final bool isMain;
  final bool isActive;

  BranchModel({
    required this.id,
    this.name,
    this.address,
    this.phone,
    required this.isMain,
    required this.isActive,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      isMain: json['isMain'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'isMain': isMain,
      'isActive': isActive,
    };
  }

  Branch toEntity() {
    return Branch(
      id: id,
      name: name,
      address: address,
      phone: phone,
      isMain: isMain,
      isActive: isActive,
    );
  }

  factory BranchModel.fromEntity(Branch entity) {
    return BranchModel(
      id: entity.id,
      name: entity.name,
      address: entity.address,
      phone: entity.phone,
      isMain: entity.isMain,
      isActive: entity.isActive,
    );
  }
}
