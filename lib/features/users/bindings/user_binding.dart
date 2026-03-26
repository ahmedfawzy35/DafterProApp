import 'package:get/get.dart';
import '../domain/usecases/user_usecases.dart';
import '../presentation/controllers/user_controller.dart';
import '../data/datasources/users_remote_data_source.dart';
import '../data/repositories/users_repository_impl.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/api_handler.dart';
import '../domain/repositories/users_repository.dart';

class UserBinding extends Bindings {
  @override
  void dependencies() {
    // Data Layer
    Get.lazyPut<UsersRemoteDataSource>(() => UsersRemoteDataSourceImpl(
          apiService: Get.find<ApiService>(),
          apiHandler: Get.find<ApiHandler>(),
        ));
    Get.lazyPut<IUsersRepository>(() => UsersRepositoryImpl(
          remoteDataSource: Get.find<UsersRemoteDataSource>(),
        ));

    // Use Cases
    Get.lazyPut(() => GetCompanyUsersUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => GetMyCompanyUsersUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => GetUserDetailsUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => CreateUserUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => UpdateUserUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => DeleteUserUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => UpdateUserPermissionsUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => GetAvailableRolesUseCase(Get.find<IUsersRepository>()));
    Get.lazyPut(() => GetAvailableBranchesUseCase(Get.find<IUsersRepository>()));

    // Controller
    Get.lazyPut(() => UserController(
          getCompanyUsersUseCase: Get.find(),
          getMyCompanyUsersUseCase: Get.find(),
          getUserDetailsUseCase: Get.find(),
          createUserUseCase: Get.find(),
          updateUserUseCase: Get.find(),
          deleteUserUseCase: Get.find(),
          updateUserPermissionsUseCase: Get.find(),
          getAvailableRolesUseCase: Get.find(),
          getAvailableBranchesUseCase: Get.find(),
        ));
  }
}
