import 'package:get/get.dart';
import '../domain/usecases/user_usecases.dart';
import '../presentation/controllers/user_controller.dart';
import '../data/datasources/users_remote_data_source.dart';
import '../data/repositories/users_repository_impl.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_handler.dart';

class UserBinding extends Bindings {
  @override
  void dependencies() {
    // Data Layer
    Get.lazyPut(() => UsersRemoteDataSourceImpl(
          dioClient: Get.find<DioClient>(),
          apiHandler: Get.find<ApiHandler>(),
        ));
    Get.lazyPut(() => UsersRepositoryImpl(
          remoteDataSource: Get.find<UsersRemoteDataSourceImpl>(),
        ));

    // Use Cases
    Get.lazyPut(() => GetCompanyUsersUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => GetMyCompanyUsersUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => GetUserDetailsUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => CreateUserUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => UpdateUserUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => DeleteUserUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => UpdateUserPermissionsUseCase(Get.find<UsersRepositoryImpl>()));
    Get.lazyPut(() => GetAvailableRolesUseCase(Get.find<UsersRepositoryImpl>()));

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
        ));
  }
}
