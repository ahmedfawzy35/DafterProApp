import 'package:get/get.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/datasources/auth_local_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../core/services/token_manager.dart';
import '../core/services/auth_session_service.dart';
import '../core/services/permission_service.dart';
import '../core/services/logger_service.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        apiService: Get.find(),
        apiHandler: Get.find(),
      ),
    );
    Get.lazyPut<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(
        tokenManager: Get.find<TokenManager>(),
        cacheService: Get.find(),
      ),
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: Get.find(),
        localDataSource: Get.find(),
      ),
    );

    Get.lazyPut(() => LoginUseCase(Get.find()));
    Get.lazyPut(() => LogoutUseCase(Get.find()));
    Get.lazyPut(() => GetCurrentUserUseCase(Get.find()));

    Get.lazyPut(
      () => AuthController(
        loginUseCase: Get.find(),
        logoutUseCase: Get.find(),
        getCurrentUserUseCase: Get.find(),
        tokenManager: Get.find<TokenManager>(),
        sessionService: Get.find<AuthSessionService>(),
        permissionService: Get.find<PermissionService>(),
        logger: Get.find<ILoggerService>(),
      ),
    );
  }
}
