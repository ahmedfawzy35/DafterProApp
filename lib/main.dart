import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localization/app_translations.dart';
import 'core/localization/localization_controller.dart';
import 'core/services/cache_service.dart';
import 'core/config/env_config.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Desktop: maximize window on start ──────────────────────
  if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    await windowManager.ensureInitialized();
    const windowOptions = WindowOptions(
      minimumSize: Size(900, 600),
      center: true,
      title: 'Dafter Pro',
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setFullScreen(true);
      await windowManager.show();
      await windowManager.focus();
    });
  } else {
    // ── Mobile: full immersive mode ───────────────────────────
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  // Synchronously await SharedPreferences to be available globally
  final sharedPrefs = await SharedPreferences.getInstance();
  Get.put<SharedPreferences>(sharedPrefs, permanent: true);

  // Inject CacheService globally 
  Get.put<CacheService>(CacheService(sharedPrefs), permanent: true);

  // Inject and initialize LocalizationController right away
  Get.put<LocalizationController>(LocalizationController(sharedPrefs),
      permanent: true);

  // Setup Environment
  EnvConfig.setEnvironment(Environment.dev); // Change to config-based logic if needed


  runApp(const DafterProApp());
}

class DafterProApp extends StatelessWidget {
  const DafterProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isArabic = Get.find<LocalizationController>().isArabic;

      return GetMaterialApp(
        title: 'Dafter Pro',
        translations: AppTranslations(),
        locale: Get.find<LocalizationController>().currentLocale,
        fallbackLocale: const Locale('ar', 'SA'),
        supportedLocales: const [
          Locale('en', 'US'),
          Locale('ar', 'SA'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialBinding: InitialBinding(),
        initialRoute: Routes.SPLASH,
        getPages: AppPages.routes,
        theme: AppTheme.lightTheme(isArabic),
        darkTheme: AppTheme.darkTheme(isArabic),
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
      );
    });
  }
}
