import 'package:get/get.dart';
import '../../../bindings/auth_binding.dart';
import '../presentation/controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    AuthBinding().dependencies(); // Initialize auth dependencies so loginUseCase is available
    Get.put(SplashController());
  }
}
