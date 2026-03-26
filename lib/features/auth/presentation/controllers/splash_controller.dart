import 'package:get/get.dart';
import '../../../../core/services/token_manager.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../routes/app_routes.dart';

class SplashController extends GetxController {
  final TokenManager _tokenManager;
  final AuthSessionService _sessionService;
  final PermissionService _permissionService;
  final ILoggerService _logger;

  SplashController({
    required TokenManager tokenManager,
    required AuthSessionService sessionService,
    required PermissionService permissionService,
    required ILoggerService logger,
  })  : _tokenManager = tokenManager,
        _sessionService = sessionService,
        _permissionService = permissionService,
        _logger = logger;

  @override
  void onInit() {
    super.onInit();
    _logger.info('[SPLASH] Starting application and checking session', tag: 'SplashController');
    _checkInitialRoute();
  }

  Future<void> _checkInitialRoute() async {
    // Artificial delay for splash feel
    await Future.delayed(const Duration(seconds: 2));

    final hasToken = await _tokenManager.getAccessToken() != null;
    if (!hasToken) {
      Get.offAllNamed(Routes.LOGIN);
      return;
    }

    final isExpired = await _tokenManager.isAccessTokenExpired();
    if (isExpired) {
      // Logic for background refresh or direct login
      final refreshSuccess = await _tryRefresh();
      if (!refreshSuccess) {
        Get.offAllNamed(Routes.LOGIN);
        return;
      }
    }

    // Session valid, load permissions and navigate
    await _permissionService.loadFromSession();
    
    final route = await _sessionService.resolveInitialRoute(
      platformRoute: Routes.SYSTEM_DASHBOARD,
      companyRoute: Routes.HOME,
    );

    _logger.info('[SPLASH] Session valid, navigating to $route', tag: 'SplashController');
    Get.offAllNamed(route);
  }

  Future<bool> _tryRefresh() async {
    // If we have a refresh token logic, use it. For now, redirect to login if expired.
    // The AuthInterceptor handles 401s during runtime, but splash needs a proactive check.
    return false; 
  }
}
