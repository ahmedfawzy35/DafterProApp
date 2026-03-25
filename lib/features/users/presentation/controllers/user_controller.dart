import 'package:get/get.dart';
import '../../../../core/entities/user.dart';
import '../../domain/usecases/user_usecases.dart';
import '../../../../core/constants/app_strings.dart';

class UserController extends GetxController {
  final GetCompanyUsersUseCase getCompanyUsersUseCase;
  final GetMyCompanyUsersUseCase getMyCompanyUsersUseCase;
  final GetUserDetailsUseCase getUserDetailsUseCase;
  final CreateUserUseCase createUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final DeleteUserUseCase deleteUserUseCase;
  final UpdateUserPermissionsUseCase updateUserPermissionsUseCase;
  final GetAvailableRolesUseCase getAvailableRolesUseCase;
  final GetAvailableBranchesUseCase getAvailableBranchesUseCase;

  UserController({
    required this.getCompanyUsersUseCase,
    required this.getMyCompanyUsersUseCase,
    required this.getUserDetailsUseCase,
    required this.createUserUseCase,
    required this.updateUserUseCase,
    required this.deleteUserUseCase,
    required this.updateUserPermissionsUseCase,
    required this.getAvailableRolesUseCase,
    required this.getAvailableBranchesUseCase,
  });

  final usersList = <User>[].obs;
  final filteredUsersList = <User>[].obs;
  final selectedUser = Rxn<User>();

  final isLoading = false.obs;
  final isOperationLoading = false.obs;
  final isLoadingRoles = false.obs;
  final isLoadingBranches = false.obs;

  // قائمة الأدوار المجلوبة من السيرفر
  final availableRoles = <String>[].obs;
  
  // قائمة الفروع
  final availableBranches = <Map<String, dynamic>>[].obs;

  String? currentCompanyId;

  void searchUsers(String query) {
    if (query.isEmpty) {
      filteredUsersList.assignAll(usersList);
    } else {
      filteredUsersList.assignAll(
        usersList.where((u) =>
            u.fullName.toLowerCase().contains(query.toLowerCase()) ||
            (u.email?.toLowerCase().contains(query.toLowerCase()) ?? false)),
      );
    }
  }

  /// جلب مستخدمي شركة محددة بواسطة companyId (للسوبر أدمن)
  Future<void> fetchCompanyUsers(String companyId) async {
    currentCompanyId = companyId;
    isLoading.value = true;
    try {
      final result = await getCompanyUsersUseCase(companyId);
      result.fold(
        (failure) {
          Get.snackbar(
            AppStrings.error.tr,
            failure.message,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        (users) {
          usersList.assignAll(users);
          filteredUsersList.assignAll(users);
        },
      );
    } catch (_) {
      Get.snackbar(
        AppStrings.error.tr,
        AppStrings.fetchUsersFailed.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// جلب الأدوار المتاحة من السيرفر — GET /api/v1/Roles
  Future<void> fetchAvailableRoles() async {
    isLoadingRoles.value = true;
    try {
      final result = await getAvailableRolesUseCase();
      result.fold(
        (failure) {
          // إذا فشل الجلب نستخدم أدوار افتراضية
          availableRoles.assignAll([
            'Admin', 'HR', 'Accountant', 'Cashier', 'Viewer'
          ]);
        },
        (roles) {
          availableRoles.assignAll(roles);
        },
      );
    } catch (_) {
      // fallback للأدوار الافتراضية في حالة خطأ غير متوقع
      availableRoles.assignAll([
        'Admin', 'HR', 'Accountant', 'Cashier', 'Viewer'
      ]);
    } finally {
      isLoadingRoles.value = false;
    }
  }

  /// جلب الفروع المتاحة من السيرفر — GET /api/v1/branches
  Future<void> fetchAvailableBranches() async {
    isLoadingBranches.value = true;
    try {
      final result = await getAvailableBranchesUseCase();
      result.fold(
        (failure) {
          availableBranches.assignAll([]);
        },
        (branches) {
          availableBranches.assignAll(branches);
        },
      );
    } catch (_) {
      availableBranches.assignAll([]);
    } finally {
      isLoadingBranches.value = false;
    }
  }

  /// جلب مستخدمي الشركة بناءً على المستخدم الحالي (من JWT)
  Future<void> fetchMyCompanyUsers() async {
    isLoading.value = true;
    try {
      final result = await getMyCompanyUsersUseCase();
      result.fold(
        (failure) {
          Get.snackbar(
            AppStrings.error.tr,
            failure.message,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        (users) {
          usersList.assignAll(users);
          filteredUsersList.assignAll(users);
        },
      );
    } catch (_) {
      Get.snackbar(
        AppStrings.error.tr,
        AppStrings.fetchUsersFailed.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createUser(User user, String password) async {
    isOperationLoading.value = true;
    try {
      final result = await createUserUseCase(user, password);
      result.fold(
        (failure) => Get.snackbar(
          AppStrings.error.tr,
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        ),
        (newUser) {
          usersList.add(newUser);
          searchUsers('');
          Get.back();
          Get.snackbar(
            AppStrings.success.tr,
            AppStrings.userCreated.tr,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      );
    } finally {
      isOperationLoading.value = false;
    }
  }

  Future<void> updateUser(User user) async {
    isOperationLoading.value = true;
    try {
      final result = await updateUserUseCase(user);
      result.fold(
        (failure) => Get.snackbar(
          AppStrings.error.tr,
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        ),
        (_) {
          final index = usersList.indexWhere((u) => u.id == user.id);
          if (index != -1) {
            usersList[index] = user;
            searchUsers('');
          }
          Get.back();
          Get.snackbar(
            AppStrings.success.tr,
            AppStrings.userUpdated.tr,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      );
    } finally {
      isOperationLoading.value = false;
    }
  }

  Future<void> deleteUser(String userId) async {
    isOperationLoading.value = true;
    try {
      final result = await deleteUserUseCase(userId);
      result.fold(
        (failure) => Get.snackbar(
          AppStrings.error.tr,
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        ),
        (_) {
          usersList.removeWhere((u) => u.id == userId);
          searchUsers('');
          Get.snackbar(
            AppStrings.success.tr,
            AppStrings.userDeleted.tr,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      );
    } finally {
      isOperationLoading.value = false;
    }
  }

  Future<void> updateUserPermissions(String userId, List<String> permissions) async {
    isOperationLoading.value = true;
    try {
      final result = await updateUserPermissionsUseCase(userId, permissions);
      result.fold(
        (failure) => Get.snackbar(
          AppStrings.error.tr,
          failure.message,
          snackPosition: SnackPosition.BOTTOM,
        ),
        (_) {
          Get.back();
          Get.snackbar(
            AppStrings.success.tr,
            AppStrings.permissionsUpdated.tr,
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      );
    } finally {
      isOperationLoading.value = false;
    }
  }
}
