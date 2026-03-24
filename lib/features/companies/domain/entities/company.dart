class Company {
  final int id;
  final String? name;
  final String? address;
  final String? businessType;
  final bool hasBranches;
  final bool manageInventory;
  final String? taxId;
  final String? commercialRegistry;

  const Company({
    required this.id,
    this.name,
    this.address,
    this.businessType,
    required this.hasBranches,
    required this.manageInventory,
    this.taxId,
    this.commercialRegistry,
  });
}
