import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/constants/app_strings.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController controller = Get.find<AuthController>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-populate fields and trigger auto-login if "Remember Me" was set
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final email = await Get.find<SecureStorageService>().getToken('saved_email');
      final pass = await Get.find<SecureStorageService>().getToken('saved_password');
      if (email != null && pass != null && mounted) {
        emailController.text = email;
        passwordController.text = pass;
        // Auto-login: trigger login automatically with saved credentials
        controller.login(email, pass);
      }
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.storefront_rounded,
                    size: 80, color: Theme.of(context).primaryColor),
                const SizedBox(height: 32),
                Text(
                  AppStrings.welcomeBack.tr,
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.signInAccount.tr,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                Obx(() => controller.errorMessage.isNotEmpty
                    ? Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 24),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.red.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(controller.errorMessage.value,
                                    style:
                                        const TextStyle(color: Colors.red))),
                          ],
                        ),
                      )
                    : const SizedBox.shrink()),
                CustomTextField(
                  controller: emailController,
                  label: AppStrings.emailAddress.tr,
                  hint: 'admin@dafterpro.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: passwordController,
                  label: AppStrings.password.tr,
                  hint: '••••••••',
                  isPassword: true,
                ),
                const SizedBox(height: 16),
                Obx(() => Row(
                      children: [
                        Checkbox(
                          value: controller.rememberMe.value,
                          onChanged: (val) =>
                              controller.rememberMe.value = val ?? false,
                        ),
                        Text(AppStrings.rememberMe.tr),
                      ],
                    )),
                const SizedBox(height: 16),
                Obx(() => PrimaryButton(
                      text: AppStrings.signIn.tr,
                      isLoading: controller.isLoading.value,
                      onPressed: () => controller.login(
                          emailController.text, passwordController.text),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
