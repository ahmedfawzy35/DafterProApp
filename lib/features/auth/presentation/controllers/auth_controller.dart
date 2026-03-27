import 'package:get/get.dart';
import '../../../../core/services/token_manager.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../routes/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/error_handler.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LogoutUseCase logoutUseCase;
  final TokenManager _tokenManager;
  final AuthSessionService _sessionService;
  final PermissionService _permissionService;
  final ILoggerService _logger;

  AuthController({
    required this.loginUseCase,
    required this.getCurrentUserUseCase,
    required this.logoutUseCase,
    required TokenManager tokenManager,
    required AuthSessionService sessionService,
    required PermissionService permissionService,
    required ILoggerService logger,
  })  : _tokenManager = tokenManager,
        _sessionService = sessionService,
        _permissionService = permissionService,
        _logger = logger;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final rememberMe = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadRememberMeFlag();
  }

  Future<void> _loadRememberMeFlag() async {
    rememberMe.value = await _tokenManager.getRememberMe();
  }

  // ─── Login ────────────────────────────────────────────────────────────────────

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = AppStrings.fillAllFields.tr;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    _logger.info('[AUTH] Attempting login', tag: 'AuthController');

    final result = await loginUseCase(
      LoginParams(email: email.trim(), password: password),
    );

    result.fold(
      (failure) {
        errorMessage.value = failure.message;
        ErrorHandler.show(failure);
        isLoading.value = false;
      },
      (authResponse) async {
        // Save tokens
        await _tokenManager.saveTokens(authResponse.accessToken, authResponse.refreshToken);
        
        // ── DEBUG: Dump JWT payload to diagnose isPlatformUser ─────────────────
        if (authResponse.accessToken.isNotEmpty) {
          final payload = await _tokenManager.decodeAccessToken();
          _logger.debug('[AUTH-DEBUG] JWT keys: ${payload?.keys.toList()}', tag: 'AuthController');
          _logger.debug('[AUTH-DEBUG] JWT payload: $payload', tag: 'AuthController');
        }
        // ──────────────────────────────────────────────────────────────────────

        // Save RememberMe flag only (no credentials stored)
        await _tokenManager.setRememberMe(rememberMe.value);

        // Reload permissions into memory for immediate UI/Route evaluation
        await _permissionService.loadFromSession();
        
        _logger.debug('[AUTH-DEBUG] isPlatformUser: ${_permissionService.isPlatformUser}', tag: 'AuthController');
        _logger.debug('[AUTH-DEBUG] roles: ${_permissionService.currentRoles}', tag: 'AuthController');

        // Delegate routing to AuthSessionService
        final route = await _sessionService.resolveInitialRoute(
          platformRoute: Routes.SYSTEM_DASHBOARD,
          companyRoute: Routes.HOME,
        );
        
        _logger.info('[AUTH] Login success, navigating to $route', tag: 'AuthController');
        Get.offAllNamed(route);
      },
    );
  }

  // ─── Logout ───────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _logger.info('[AUTH] Logging out', tag: 'AuthController');
    
    _permissionService.clear();
    await logoutUseCase(NoParams());
    await _tokenManager.clearTokens();
    
    Get.offAllNamed(Routes.LOGIN);
  }
}
