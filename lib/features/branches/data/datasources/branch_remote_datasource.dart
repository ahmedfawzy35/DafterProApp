import 'package:dartz/dartz.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/api_service.dart';
import '../models/branch_model.dart';

abstract class BranchRemoteDataSource {
  Future<List<BranchModel>> getBranches();
  Future<BranchModel> getBranchById(int id);
  Future<BranchModel> createBranch(BranchModel branch);
  Future<Unit> updateBranch(BranchModel branch);
  Future<Unit> deleteBranch(int id);
  Future<Map<String, dynamic>> getBranchStatus(int id);
}

class BranchRemoteDataSourceImpl implements BranchRemoteDataSource {
  final ApiService apiService;
  final ApiHandler apiHandler;

  BranchRemoteDataSourceImpl({
    required this.apiService,
    required this.apiHandler,
  });

  @override
  Future<List<BranchModel>> getBranches() async {
    return await apiHandler.request<List<BranchModel>>(
      call: apiService.get('/api/v1/branches'),
      converter: (data) {
        if (data is List) return data.map((item) => BranchModel.fromJson(item)).toList();
        if (data is Map<String, dynamic> && data['data'] is List) {
          return (data['data'] as List).map((item) => BranchModel.fromJson(item)).toList();
        }
        return [];
      },
    );
  }

  @override
  Future<BranchModel> getBranchById(int id) async {
    return await apiHandler.request<BranchModel>(
      call: apiService.get('/api/v1/branches/$id'),
      converter: (data) => BranchModel.fromJson(data),
    );
  }

  @override
  Future<BranchModel> createBranch(BranchModel branch) async {
    return await apiHandler.request<BranchModel>(
      call: apiService.post('/api/v1/branches', data: branch.toJson()),
      converter: (data) => BranchModel.fromJson(data),
    );
  }

  @override
  Future<Unit> updateBranch(BranchModel branch) async {
    await apiHandler.request<String>(
      call: apiService.put('/api/v1/branches/${branch.id}', data: branch.toJson()),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<Unit> deleteBranch(int id) async {
    await apiHandler.request<String>(
      call: apiService.delete('/api/v1/branches/$id'),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<Map<String, dynamic>> getBranchStatus(int id) async {
    return await apiHandler.request<Map<String, dynamic>>(
      call: apiService.get('/api/v1/branches/$id/status'),
      converter: (data) => data as Map<String, dynamic>,
    );
  }
}
