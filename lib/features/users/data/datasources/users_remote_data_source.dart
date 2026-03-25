import 'package:dartz/dartz.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/models/user_model.dart';

abstract class UsersRemoteDataSource {
  /// جلب مستخدمي الشركة بواسطة companyId
  Future<List<UserModel>> getUsersByCompany(int companyId);

  /// جلب مستخدمي الشركة بناءً على المستخدم الحالي (من JWT)
  Future<List<UserModel>> getMyCompanyUsers();

  /// جلب الأدوار المتاحة في النظام — GET /api/v1/Roles
  Future<List<String>> getAvailableRoles();

  /// جلب الفروع المتاحة في النظام — GET /api/v1/branches
  Future<List<Map<String, dynamic>>> getAvailableBranches();

  Future<UserModel> getUserDetails(int userId);
  Future<UserModel> createUser(UserModel user, String password);
  Future<Unit> updateUser(UserModel user);
  Future<Unit> deleteUser(int userId);
  Future<Unit> updateUserPermissions(int userId, List<String> permissions);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  final DioClient dioClient;
  final ApiHandler apiHandler;

  UsersRemoteDataSourceImpl({
    required this.dioClient,
    required this.apiHandler,
  });

  @override
  Future<List<UserModel>> getUsersByCompany(int companyId) async {
    // ✅ SuperAdmin endpoint: GET /api/v1/Company/{id}/users
    return await apiHandler.request<List<UserModel>>(
      call: dioClient.dio.get('/api/v1/Company/$companyId/users'),
      converter: (data) {
        if (data is List) {
          return data.map((item) => UserModel.fromJson(item)).toList();
        } else if (data is Map<String, dynamic> && data['data'] != null) {
          final list = data['data'];
          if (list is List) {
            return list.map((item) => UserModel.fromJson(item)).toList();
          }
        }
        return [];
      },
    );
  }

  @override
  Future<List<UserModel>> getMyCompanyUsers() async {
    return await apiHandler.request<List<UserModel>>(
      call: dioClient.dio.get('/api/v1/users'),
      converter: (data) {
        if (data is List) {
          return data.map((item) => UserModel.fromJson(item)).toList();
        } else if (data is Map<String, dynamic> && data['data'] != null) {
          final list = data['data'];
          if (list is List) {
            return list.map((item) => UserModel.fromJson(item)).toList();
          }
        }
        return [];
      },
    );
  }

  @override
  Future<List<String>> getAvailableRoles() async {
    // ✅ GET /api/v1/Roles — يجلب الأدوار الحقيقية من قاعدة البيانات
    return await apiHandler.request<List<String>>(
      call: dioClient.dio.get('/api/v1/Roles'),
      converter: (data) {
        List<dynamic> list = [];
        if (data is List) {
          list = data;
        } else if (data is Map<String, dynamic> && data['data'] is List) {
          list = data['data'] as List;
        }
        return list
            .map((item) => (item is Map<String, dynamic>)
                ? (item['name'] as String? ?? '')
                : item.toString())
            .where((name) => name.isNotEmpty)
            .toList();
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getAvailableBranches() async {
    return await apiHandler.request<List<Map<String, dynamic>>>(
      call: dioClient.dio.get('/api/v1/branches'),
      converter: (data) {
        if (data is List) {
          return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
        } else if (data is Map<String, dynamic> && data['data'] != null) {
          final list = data['data'];
          if (list is List) {
            return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
          }
        }
        return [];
      },
    );
  }

  @override
  Future<UserModel> getUserDetails(int userId) async {
    return await apiHandler.request<UserModel>(
      call: dioClient.dio.get('/api/v1/users/$userId'),
      converter: (data) => UserModel.fromJson(data),
    );
  }

  @override
  Future<UserModel> createUser(UserModel user, String password) async {
    final payload = {
      'email': user.email,
      'password': password,
      'role': user.role,
      if (user.name != null) 'userName': user.name,
      if (user.companyId != null) 'companyId': user.originalCompanyId,
      if (user.branchId != null) 'branchId': user.originalBranchId,
    };

    return await apiHandler.request<UserModel>(
      call: dioClient.dio.post('/api/v1/users', data: payload),
      converter: (data) => UserModel.fromJson(data),
    );
  }

  @override
  Future<Unit> updateUser(UserModel user) async {
    await apiHandler.request<String>(
      call: dioClient.dio.put('/api/v1/users/${user.id}', data: user.toJson()),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<Unit> deleteUser(int userId) async {
    await apiHandler.request<String>(
      call: dioClient.dio.delete('/api/v1/users/$userId'),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<Unit> updateUserPermissions(
    int userId,
    List<String> permissions,
  ) async {
    await apiHandler.request<String>(
      call: dioClient.dio.put('/api/v1/users/$userId/roles', data: permissions),
      converter: (data) => '',
    );
    return unit;
  }
}
