import '../../../../core/network/api_handler.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/token_model.dart';
import '../../../../core/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<TokenModel> login(String email, String password);
  Future<UserModel> getCurrentUser();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiService apiService;
  final ApiHandler apiHandler;

  AuthRemoteDataSourceImpl({
    required this.apiService,
    required this.apiHandler,
  });

  @override
  Future<TokenModel> login(String email, String password) async {
    return await apiHandler.request<TokenModel>(
      call: apiService.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      ),
      converter: (data) => TokenModel.fromJson(data),
    );
  }

  @override
  Future<UserModel> getCurrentUser() async {
    return await apiHandler.request<UserModel>(
      call: apiService.get(ApiConstants.me),
      converter: (data) => UserModel.fromJson(data),
    );
  }

  @override
  Future<void> logout() async {
    await apiHandler.request<String>(
      call: apiService.post(ApiConstants.revokeToken),
      converter: (data) => '',
    );
  }
}
