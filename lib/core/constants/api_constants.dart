class ApiConstants {
  static const String baseUrl =
      'https://localhost:7199'; // Update with real backend URL

  // Auth Endpoints
  static const String login = '/api/v1/Auth/login';
  static const String register = '/api/v1/Auth/register';
  static const String me = '/api/v1/Auth/me';
  static const String refreshToken = '/api/v1/Auth/refresh-token';
  static const String revokeToken = '/api/v1/Auth/revoke-token';
  static const String changePassword = '/api/v1/Auth/change-password';

  // Branch
  static const String branches = '/api/v1/branches';

  // Companies
  static const String companies = '/api/v1/Company';

  // Attendance`
  static const String attendance = '/api/v1/attendance';
  static const String attendanceRecord = '/api/v1/attendance/record';

  // Cash Transactions
  static const String cashTransactions = '/api/v1/CashTransactions';
}
