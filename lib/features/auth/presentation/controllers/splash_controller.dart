import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../domain/usecases/login_usecase.dart';

class SplashController extends GetxController {
  final SecureStorageService _storage = Get.find<SecureStorageService>();

  @override
  void onInit() {
    super.onInit();
    _checkInitialRoute();
  }

  Future<void> _checkInitialRoute() async {
    // Keep splash screen visible for a brief moment
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final accessToken = await _storage.getToken('access_token');
      final savedEmail = await _storage.getToken('saved_email');
      final savedPassword = await _storage.getToken('saved_password');

      if (accessToken != null && accessToken.isNotEmpty) {
        bool isExpired = JwtDecoder.isExpired(accessToken);
        if (!isExpired) {
          _routeToApp(accessToken);
          return;
        }
      }

      // If token is expired or missing, check if we have remembered credentials
      if (savedEmail != null && savedPassword != null && savedEmail.isNotEmpty && savedPassword.isNotEmpty) {
        final loginUseCase = Get.find<LoginUseCase>();
        final result = await loginUseCase(
          LoginParams(email: savedEmail.trim(), password: savedPassword),
        );

        return result.fold(
          (failure) => Get.offAllNamed(Routes.LOGIN),
          (success) {
            _routeToApp(success.accessToken);
          },
        );
      }

      // Default route
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  void _routeToApp(String token) {
    try {
      final decodedToken = JwtDecoder.decode(token);
      bool isPlatformUser = false;
      final claimKey = decodedToken.keys.firstWhere(
        (k) =>
            k.toLowerCase() == 'isplatformuser' ||
            k.toLowerCase().endsWith('/isplatformuser'),
        orElse: () => '',
      );

      if (claimKey.isNotEmpty) {
        final value = decodedToken[claimKey].toString().toLowerCase();
        isPlatformUser = (value == 'true' || value == '1');
      }

      if (isPlatformUser) {
        Get.offAllNamed(Routes.SYSTEM_DASHBOARD);
      } else {
        Get.offAllNamed(Routes.HOME);
      }
    } catch (e) {
      Get.offAllNamed(Routes.HOME);
    }
  }
}
