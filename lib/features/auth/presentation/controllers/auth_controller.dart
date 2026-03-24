import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../../../routes/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LogoutUseCase logoutUseCase;

  AuthController({
    required this.loginUseCase,
    required this.getCurrentUserUseCase,
    required this.logoutUseCase,
  });

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final rememberMe = false.obs;

  final SecureStorageService _storage = Get.find<SecureStorageService>();

  @override
  void onInit() {
    super.onInit();
    _checkRememberMe();
  }

  /// Only sets rememberMe flag if saved credentials exist.
  /// Auto-login is triggered by LoginScreen after populating fields.
  Future<void> _checkRememberMe() async {
    final savedEmail = await _storage.getToken('saved_email');
    final savedPassword = await _storage.getToken('saved_password');
    if (savedEmail != null && savedPassword != null) {
      rememberMe.value = true;
    }
  }

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = AppStrings.fillAllFields.tr;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    final result = await loginUseCase(
      LoginParams(email: email.trim(), password: password),
    );

    result.fold(
      (failure) {
        errorMessage.value = failure.message;
        Get.snackbar(
          AppStrings.loginFailed.tr,
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        isLoading.value = false;
      },
      (success) {
        try {
          final decodedToken = JwtDecoder.decode(success.accessToken);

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

          if (rememberMe.value) {
            _storage.saveToken('saved_email', email);
            _storage.saveToken('saved_password', password);
          } else {
            _storage.deleteToken('saved_email');
            _storage.deleteToken('saved_password');
          }
        } catch (e) {
          Get.offAllNamed(Routes.HOME);
        }
      },
    );
  }

}
