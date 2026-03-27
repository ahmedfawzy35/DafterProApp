class Branch {
  final int id;
  final String? name;
  final String? address;
  final String? phone;
  final bool isMain;
  final bool isActive;

  const Branch({
    required this.id,
    this.name,
    this.address,
    this.phone,
    this.isMain = false,
    this.isActive = true,
  });
}
