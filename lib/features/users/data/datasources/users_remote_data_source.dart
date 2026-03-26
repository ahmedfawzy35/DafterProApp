import 'package:dartz/dartz.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/models/user_model.dart';

abstract class UsersRemoteDataSource {
  Future<List<UserModel>> getUsersByCompany(int companyId);
  Future<List<UserModel>> getMyCompanyUsers();
  Future<List<String>> getAvailableRoles();
  Future<List<Map<String, dynamic>>> getAvailableBranches();
  Future<UserModel> getUserDetails(int userId);
  Future<UserModel> createUser(UserModel user, String password);
  Future<Unit> updateUser(UserModel user);
  Future<Unit> deleteUser(int userId);
  Future<Unit> updateUserPermissions(int userId, List<String> permissions);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  final ApiService apiService;
  final ApiHandler apiHandler;

  UsersRemoteDataSourceImpl({
    required this.apiService,
    required this.apiHandler,
  });

  @override
  Future<List<UserModel>> getUsersByCompany(int companyId) async {
    return await apiHandler.request<List<UserModel>>(
      call: apiService.get('/api/v1/Company/$companyId/users'),
      converter: (data) {
        if (data is List) return data.map((item) => UserModel.fromJson(item)).toList();
        if (data is Map<String, dynamic> && data['data'] is List) {
          return (data['data'] as List).map((item) => UserModel.fromJson(item)).toList();
        }
        return [];
      },
    );
  }

  @override
  Future<List<UserModel>> getMyCompanyUsers() async {
    return await apiHandler.request<List<UserModel>>(
      call: apiService.get('/api/v1/users'),
      converter: (data) {
        if (data is List) {
          return data.map((item) => UserModel.fromJson(item)).toList();
        }
        if (data is Map<String, dynamic> && data['data'] is List) {
          return (data['data'] as List).map((item) => UserModel.fromJson(item)).toList();
        }
        return [];
      },
    );
  }

  @override
  Future<List<String>> getAvailableRoles() async {
    return await apiHandler.request<List<String>>(
      call: apiService.get('/api/v1/Roles'),
      converter: (data) {
        List<dynamic> list = [];
        if (data is List) {
          list = data;
        } else if (data is Map<String, dynamic> && data['data'] is List) {
          list = data['data'] as List;
        }
        return list
            .map((item) => item is Map<String, dynamic> ? (item['name'] as String? ?? '') : item.toString())
            .where((name) => name.isNotEmpty)
            .toList();
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getAvailableBranches() async {
    return await apiHandler.request<List<Map<String, dynamic>>>(
      call: apiService.get('/api/v1/branches'),
      converter: (data) {
        if (data is List) return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
        if (data is Map<String, dynamic> && data['data'] is List) {
          return (data['data'] as List).map((item) => Map<String, dynamic>.from(item as Map)).toList();
        }
        return [];
      },
    );
  }

  @override
  Future<UserModel> getUserDetails(int userId) async {
    return await apiHandler.request<UserModel>(
      call: apiService.get('/api/v1/users/$userId'),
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
      call: apiService.post('/api/v1/users', data: payload),
      converter: (data) => UserModel.fromJson(data),
    );
  }

  @override
  Future<Unit> updateUser(UserModel user) async {
    await apiHandler.request<String>(
      call: apiService.put('/api/v1/users/${user.id}', data: user.toJson()),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<Unit> deleteUser(int userId) async {
    await apiHandler.request<String>(
      call: apiService.delete('/api/v1/users/$userId'),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<Unit> updateUserPermissions(int userId, List<String> permissions) async {
    await apiHandler.request<String>(
      call: apiService.put('/api/v1/users/$userId/roles', data: permissions),
      converter: (data) => '',
    );
    return unit;
  }
}
