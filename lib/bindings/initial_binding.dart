import '../core/services/logger_service.dart';
import '../core/utils/error_handler.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/services/secure_storage_service.dart';
import '../core/services/token_manager.dart';
import '../core/services/auth_session_service.dart';
import '../core/network/dio_client.dart';
import '../core/network/api_service.dart';
import '../core/network/api_handler.dart';
import '../core/services/permission_service.dart';

/// Global DI registration executed before any route is shown.
/// Order matters: services that depend on others must be registered after
/// their dependencies.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Layer 1: Storage primitives ──────────────────────────────────────────
    Get.lazyPut(() => const FlutterSecureStorage(), fenix: true);
    Get.lazyPut(
      () => SecureStorageService(Get.find<FlutterSecureStorage>()),
      fenix: true,
    );

    // ── Layer 2: Token & Session management ──────────────────────────────────
    Get.lazyPut(
      () => TokenManager(Get.find<SecureStorageService>()),
      fenix: true,
    );
    Get.lazyPut(
      () => AuthSessionService(Get.find<TokenManager>()),
      fenix: true,
    );

    // ── Layer 3: Network ─────────────────────────────────────────────────────
    // DioClient now uses TokenManager and ILoggerService
    Get.lazyPut(
      () => DioClient(Get.find<TokenManager>(), Get.find<ILoggerService>()),
      fenix: true,
    );
    Get.lazyPut<ApiService>(
      () => ApiServiceImpl(Get.find<DioClient>().dio),
      fenix: true,
    );
    Get.lazyPut(() => ApiHandler(), fenix: true);

    // ── Layer 4: Foundation Services ─────────────────────────────────────────
    // PermissionService acts as a single-source synchronous auth claim holder.
    // Making it permanent ensures it outlives features and is available for guards.
    Get.put(PermissionService(Get.find<AuthSessionService>()), permanent: true);

    // ── Layer 5: Logging & Error Handling ────────────────────────────────────
    final logger = Get.put<ILoggerService>(LoggerServiceImpl(), permanent: true);
    ErrorHandler.init(logger);
  }
}
