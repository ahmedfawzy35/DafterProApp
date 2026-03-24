import 'package:dartz/dartz.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/dio_client.dart';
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
  final DioClient dioClient;
  final ApiHandler apiHandler;

  CompanyRemoteDataSourceImpl({required this.dioClient, required this.apiHandler});

  @override
  Future<CompanyModel> getMyCompany() async {
    return await apiHandler.request<CompanyModel>(
      call: dioClient.dio.get('${ApiConstants.companies}/my'),
      converter: (data) => CompanyModel.fromJson(data),
    );
  }

  @override
  Future<CompanyModel> createCompany(CompanyModel company) async {
    return await apiHandler.request<CompanyModel>(
      call: dioClient.dio.post(ApiConstants.companies, data: company.toJson()..remove('id')),
      converter: (data) => CompanyModel.fromJson(data),
    );
  }

  @override
  Future<Unit> updateMyCompany(CompanyModel company) async {
    await apiHandler.request<String>(
      call: dioClient.dio.put('${ApiConstants.companies}/my', data: company.toJson()),
      converter: (data) => '',
    );
    return unit;
  }

  @override
  Future<List<CompanyModel>> getAllCompanies({int page = 1, int size = 20, String search = ''}) async {
    return await apiHandler.request<List<CompanyModel>>(
      call: dioClient.dio.get(
        ApiConstants.companies,
        queryParameters: {
          'PageNumber': page,
          'PageSize': size,
          if (search.isNotEmpty) 'Search': search,
        },
      ),
      converter: (data) {
        // Handling both List and PagedResponse format from ASP.NET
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
      call: dioClient.dio.delete('${ApiConstants.companies}/$id'),
      converter: (data) => '',
    );
    return unit;
  }
}
