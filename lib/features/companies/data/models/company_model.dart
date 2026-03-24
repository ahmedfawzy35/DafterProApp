import '../../domain/entities/company.dart';

class CompanyModel {
  final int id;
  final String? name;
  final String? address;
  final String? businessType;
  final bool hasBranches;
  final bool manageInventory;
  final String? taxId;
  final String? commercialRegistry;

  CompanyModel({
    required this.id,
    this.name,
    this.address,
    this.businessType,
    required this.hasBranches,
    required this.manageInventory,
    this.taxId,
    this.commercialRegistry,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String?,
      address: json['address'] as String?,
      businessType: json['businessType'] as String?,
      hasBranches: json['hasBranches'] as bool? ?? false,
      manageInventory: json['manageInventory'] as bool? ?? false,
      taxId: json['taxId'] as String?,
      commercialRegistry: json['commercialRegistry'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'businessType': businessType,
      'hasBranches': hasBranches,
      'manageInventory': manageInventory,
      'taxId': taxId,
      'commercialRegistry': commercialRegistry,
    };
  }

  Company toEntity() {
    return Company(
      id: id,
      name: name,
      address: address,
      businessType: businessType,
      hasBranches: hasBranches,
      manageInventory: manageInventory,
      taxId: taxId,
      commercialRegistry: commercialRegistry,
    );
  }

  factory CompanyModel.fromEntity(Company entity) {
    return CompanyModel(
      id: entity.id,
      name: entity.name,
      address: entity.address,
      businessType: entity.businessType,
      hasBranches: entity.hasBranches,
      manageInventory: entity.manageInventory,
      taxId: entity.taxId,
      commercialRegistry: entity.commercialRegistry,
    );
  }
}
