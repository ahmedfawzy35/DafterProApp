import 'package:get/get.dart';
import '../../../../shared/models/dashboard_tab.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../../core/entities/user.dart';
import '../../../../core/usecases/usecase.dart';

class SystemDashboardController extends GetxController {
  final GetCurrentUserUseCase getCurrentUserUseCase;

  SystemDashboardController({required this.getCurrentUserUseCase});

  final RxList<DashboardTab> openTabs = <DashboardTab>[].obs;
  final RxInt activeTabIndex = 0.obs;
  final currentUser = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    _fetchCurrentUser();
  }

  Future<void> _fetchCurrentUser() async {
    final result = await getCurrentUserUseCase(NoParams());
    result.fold(
      (failure) => null,
      (user) => currentUser.value = user,
    );
  }

  void openTab(DashboardTab newTab) {
    final existingIndex = openTabs.indexWhere((t) => t.id == newTab.id);
    if (existingIndex != -1) {
      activeTabIndex.value = existingIndex;
    } else {
      openTabs.add(newTab);
      activeTabIndex.value = openTabs.length - 1;
    }
  }

  void closeTab(String id) {
    final index = openTabs.indexWhere((t) => t.id == id);
    if (index != -1) {
      openTabs.removeAt(index);
      
      if (openTabs.isEmpty) {
        activeTabIndex.value = 0; 
      } else if (activeTabIndex.value >= index) {
        if (activeTabIndex.value >= openTabs.length) {
          activeTabIndex.value = openTabs.length - 1;
        } else if (activeTabIndex.value == index) {
          activeTabIndex.value = index > 0 ? index - 1 : 0;
        } else {
          activeTabIndex.value--;
        }
      }
    }
  }
}
