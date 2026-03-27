/// Defines the centralized AppRoles matching the exact backend constant names.
class AppRoles {
  const AppRoles._();

  // Platform Level Roles
  static const String superAdmin = 'SuperAdmin';

  // Tenant Level Roles
  static const String owner = 'Owner';
  static const String manager = 'Manager';
  static const String accountant = 'Accountant';
  static const String sales = 'Sales';
  static const String inventoryClerk = 'InventoryClerk';

  /// All roles in the system
  static const List<String> all = [
    superAdmin,
    owner,
    manager,
    accountant,
    sales,
    inventoryClerk,
  ];
}
