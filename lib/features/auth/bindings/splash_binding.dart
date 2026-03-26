import 'package:get/get.dart';
import '../../../bindings/auth_binding.dart';
import '../../../core/services/token_manager.dart';
import '../../../core/services/auth_session_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/services/logger_service.dart';
import '../presentation/controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // Ensures auth-related dependencies (LoginUseCase, repository, etc.) are available
    AuthBinding().dependencies();

    Get.put(
      SplashController(
        tokenManager: Get.find<TokenManager>(),
        sessionService: Get.find<AuthSessionService>(),
        permissionService: Get.find<PermissionService>(),
        logger: Get.find<ILoggerService>(),
      ),
    );
  }
}
