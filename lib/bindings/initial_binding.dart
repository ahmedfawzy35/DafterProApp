import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/secure_storage_service.dart';
import '../core/services/cache_service.dart';
import '../core/network/dio_client.dart';
import '../core/network/api_handler.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const FlutterSecureStorage(), fenix: true);
    Get.lazyPut(() => SecureStorageService(Get.find()), fenix: true);
    Get.lazyPut(() => CacheService(Get.find<SharedPreferences>()), fenix: true);
    
    Get.lazyPut(() => DioClient(Get.find()), fenix: true);
    Get.lazyPut(() => ApiHandler(), fenix: true);
  }
}
