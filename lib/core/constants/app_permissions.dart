/// Defines the centralized AppPermissions matching the exact backend constant names.
/// No UI element should use raw strings to check permissions.
class AppPermissions {
  const AppPermissions._();

  // ── Platform Level (مدير النظام) ──────────────────────────────────────────
  static const String platformCompaniesView = 'platform.companies.view';
  static const String platformCompaniesManage = 'platform.companies.manage';
  static const String platformSubscriptionsView = 'platform.subscriptions.view';
  static const String platformSubscriptionsManage = 'platform.subscriptions.manage';
  static const String platformUsersManage = 'platform.Users.manage';

  // ── Tenant Level (الشركة / المستأجر) ───────────────────────────────────────
  
  // Employees (الموظفون)
  static const String employeesView = 'employees.view';
  static const String employeesCreate = 'employees.create';
  static const String employeesEdit = 'employees.edit';
  static const String employeesDelete = 'employees.delete';
  static const String employeesPayroll = 'employees.payroll';
  static const String employeesLoans = 'employees.loans';

  // Attendance (الحضور والغياب)
  static const String attendanceView = 'attendance.view';
  static const String attendanceRecord = 'attendance.record';

  // Sales (المبيعات)
  static const String salesView = 'sales.view';
  static const String salesCreate = 'sales.create';
  static const String salesDelete = 'sales.delete';
  static const String salesRefund = 'sales.refund';

  // Inventory (المخزون)
  static const String inventoryView = 'inventory.view';
  static const String inventoryCreate = 'inventory.create';
  static const String inventoryEdit = 'inventory.edit';
  static const String inventoryDelete = 'inventory.delete';
  static const String inventoryAdjustment = 'inventory.stock_adjustment';

  // Customers (العملاء)
  static const String customersView = 'customers.view';
  static const String customersCreate = 'customers.create';
  static const String customersEdit = 'customers.edit';
  static const String customersDelete = 'customers.delete';

  // Settings (الإعدادات)
  static const String settingsGeneral = 'settings.general';
  static const String settingsUsers = 'settings.users';
  static const String settingsRoles = 'settings.roles';
  static const String settingsBilling = 'settings.billing';
  static const String settingsBranches = 'settings.branches';
}
