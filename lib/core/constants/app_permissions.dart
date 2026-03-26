/// Defines the centralized AppPermissions matching the exact backend constant names.
/// No UI element should use raw strings to check permissions.
class AppPermissions {
  const AppPermissions._();

  // ── Users ────────────────────────────────────────────────────────────────
  static const String usersCreate = 'Permissions.Users.Create';
  static const String usersUpdate = 'Permissions.Users.Update';
  static const String usersDelete = 'Permissions.Users.Delete';
  static const String usersView = 'Permissions.Users.View';

  // ── Companies ────────────────────────────────────────────────────────────
  static const String companiesCreate = 'Permissions.Companies.Create';
  static const String companiesUpdate = 'Permissions.Companies.Update';
  static const String companiesDelete = 'Permissions.Companies.Delete';
  static const String companiesView = 'Permissions.Companies.View';

  // ── Subscriptions ────────────────────────────────────────────────────────
  static const String subscriptionsManage = 'Permissions.Subscriptions.Manage';
  static const String subscriptionsView = 'Permissions.Subscriptions.View';
}
