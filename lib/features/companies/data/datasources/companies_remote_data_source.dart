import 'package:dartz/dartz.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/company_model.dart';

abstract class CompanyRemoteDataSource {
  Future<CompanyModel> getMyCompany();
  Future<CompanyModel> createCompany(CompanyModel company);
  Future<Unit> updateMyCompany(CompanyModel company);
  Future<List<CompanyModel>> getAllCompanies({int page = 1, int size = 20, String search = ''});
  Future<Unit> deleteCompany(int id);
}

class CompanyRemoteDataSourceImpl implements CompanyRemoteDataSource {
  final ApiService apiService;
  final ApiHandler apiHandler;

  CompanyRemoteDataSourceImpl({required this.apiService, required this.apiHandler});

  @override
  Future<CompanyModel> getMyCompany() async {
    return await apiHandler.request<CompanyModel>(
      call: apiService.get('${ApiConstants.companies}/my'),
      converter: (data) => CompanyModel.fromJson(data),
    );
  }

  @override
  Future<CompanyModel> createCompany(CompanyModel company) async {
    return await apiHandler.request<CompanyModel>(
      call: apiService.post(ApiConstants.companies, data: company.toJson()..remove('id')),
      converter: (data) => CompanyModel.fromJson(data),
    );
  }

  @override
  Future<Unit> updateMyCompany(CompanyModel company) async {
    await apiHandler.request<String>(
      call: apiService.put('${ApiConstants.companies}/my', data: company.toJson()),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<List<CompanyModel>> getAllCompanies({int page = 1, int size = 20, String search = ''}) async {
    return await apiHandler.request<List<CompanyModel>>(
      call: apiService.get(
        ApiConstants.companies,
        queryParameters: {
          'PageNumber': page,
          'PageSize': size,
          if (search.isNotEmpty) 'Search': search,
        },
      ),
      converter: (data) {
        if (data is List) {
          return data.map((e) => CompanyModel.fromJson(e)).toList();
        } else if (data is Map<String, dynamic> && data['items'] != null) {
          return (data['items'] as List).map((e) => CompanyModel.fromJson(e)).toList();
        } else if (data is Map<String, dynamic> && data['data'] != null) {
          return (data['data'] as List).map((e) => CompanyModel.fromJson(e)).toList();
        }
        return [];
      },
    );
  }

  @override
  Future<Unit> deleteCompany(int id) async {
    await apiHandler.request<String>(
      call: apiService.delete('${ApiConstants.companies}/$id'),
      converter: (data) => '',
    );
    return unit;
  }
}
