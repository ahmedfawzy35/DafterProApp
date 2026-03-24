import 'package:get/get.dart';
import '../../domain/models/dashboard_tab.dart';

class SystemDashboardController extends GetxController {
  final RxList<DashboardTab> openTabs = <DashboardTab>[].obs;
  final RxInt activeTabIndex = 0.obs;

  void openTab(DashboardTab newTab) {
    // Check if the tab already exists
    final existingIndex = openTabs.indexWhere((t) => t.id == newTab.id);
    if (existingIndex != -1) {
      // Just switch to it
      activeTabIndex.value = existingIndex;
    } else {
      // Add it to the end and make it active
      openTabs.add(newTab);
      activeTabIndex.value = openTabs.length - 1;
    }
  }

  void closeTab(String id) {
    final index = openTabs.indexWhere((t) => t.id == id);
    if (index != -1) {
      openTabs.removeAt(index);
      
      // We must adjust the active index to prevent out-of-bounds
      // and ensure a smooth user experience.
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
