import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/system_dashboard_controller.dart';
import '../../../../shared/models/dashboard_tab.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/localization/localization_controller.dart';
import 'package:window_manager/window_manager.dart';

import 'system_companies_list_screen.dart';

import '../../../subscriptions/presentation/screens/subscriptions_management_screen.dart';

class SystemDashboardScreen extends GetView<SystemDashboardController> {
  const SystemDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Basic Layout with Sidebar and Main Content Area
    return Scaffold(
      body: Row(
        children: [
          // 1. Sidebar Menu (Desktop styling)
          Container(
           width: 260,
           color: const Color(0xFF1E1E2C), // Distinct very dark UI for Platform Admin
           child: Column(
             children: [
               DrawerHeader(
                 decoration: const BoxDecoration(
                   gradient: LinearGradient(
                     colors: [Color(0xFF2A2D3E), Color(0xFF1E1E2C)],
                     begin: Alignment.topLeft,
                     end: Alignment.bottomRight,
                   ),
                 ),
                 child: Obx(() => Row(
                   children: [
                     CircleAvatar(
                       radius: 30,
                       backgroundColor: Colors.orangeAccent,
                       child: Text(
                         controller.currentUser.value?.fullName.isNotEmpty == true 
                             ? controller.currentUser.value!.fullName[0].toUpperCase() 
                             : 'U',
                         style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                       ),
                     ),
                     const SizedBox(width: 16),
                     Expanded(
                       child: Column(
                         mainAxisAlignment: MainAxisAlignment.center,
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(controller.currentUser.value?.fullName ?? AppStrings.superAdmin.tr, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                           const SizedBox(height: 4),
                           Text(controller.currentUser.value?.role.isNotEmpty == true ? controller.currentUser.value!.role : AppStrings.platformControl.tr, style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, letterSpacing: 1)),
                         ],
                       ),
                     ),
                   ],
                 )),
               ),
               ListTile(
                 leading: const Icon(Icons.business_center, color: Colors.white70),
                 title: Text(AppStrings.companies.tr, style: const TextStyle(color: Colors.white, fontSize: 15)),
                 hoverColor: Colors.white10,
                 onTap: () {
                   controller.openTab(DashboardTab(
                     id: 'companies',
                     title: AppStrings.companies.tr,
                     icon: Icons.business_center,
                     view: const SystemCompaniesListScreen(),
                   ));
                 },
               ),
               ListTile(
                 leading: const Icon(Icons.subscriptions, color: Colors.white70),
                 title: Text(AppStrings.subscriptions.tr, style: const TextStyle(color: Colors.white, fontSize: 15)),
                 hoverColor: Colors.white10,
                 onTap: () {
                   controller.openTab(DashboardTab(
                     id: 'subscriptions',
                     title: AppStrings.subscriptions.tr,
                     icon: Icons.subscriptions,
                     view: const SubscriptionsManagementScreen(),
                   ));
                 },
               ),
               const Spacer(),
               const Divider(color: Colors.white24, height: 1),
               Obx(() => ListTile(
                 leading: const Icon(Icons.language, color: Colors.blueAccent),
                 title: Text(LocalizationController.to.isArabic ? 'English' : 'عربي', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                 hoverColor: Colors.blueAccent.withValues(alpha: 0.1),
                 onTap: () => LocalizationController.to.toggleLanguage(),
               )),
               ListTile(
                 leading: const Icon(Icons.logout, color: Colors.redAccent),
                 title: Text(AppStrings.logout.tr, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                 hoverColor: Colors.redAccent.withValues(alpha: 0.1),
                 onTap: () async {
                   final authController = Get.find<AuthController>();
                   await authController.logout();
                 },
               ),
               const SizedBox(height: 16),
             ],
           ),
         ),
          // 2. Main Content Area containing Custom Tabs and IndexedStack
          Expanded(
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  // Tab Headers Row with Window Controls
                  Container(
                    height: 50,
                    color: Colors.grey.shade100, // Background color for the tab bar area
                    width: double.infinity,
                    child: Row(
                      children: [
                        Expanded(
                          child: Obx(() => SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(
                                controller.openTabs.length,
                                (index) {
                                  final tab = controller.openTabs[index];
                                  final isActive = index == controller.activeTabIndex.value;
                                  return GestureDetector(
                                    onTap: () => controller.activeTabIndex.value = index,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      margin: const EdgeInsets.only(top: 8, right: 2, left: 2),
                                      decoration: BoxDecoration(
                                        color: isActive ? Colors.white : Colors.grey.shade300,
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                        border: Border.all(color: Colors.grey.shade400, width: 0.5),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(tab.icon, size: 16, color: isActive ? Theme.of(context).primaryColor : Colors.grey.shade700),
                                          const SizedBox(width: 8),
                                          Text(
                                            tab.title,
                                            style: TextStyle(
                                              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                              color: isActive ? Colors.black : Colors.black87,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          InkWell(
                                            onTap: () => controller.closeTab(tab.id),
                                            hoverColor: Colors.red.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(50),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4.0),
                                              child: Icon(Icons.close, size: 14, color: Colors.grey.shade600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          )),
                        ),
                        // Window Controls
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.minimize),
                              onPressed: () async {
                                await windowManager.minimize();
                              },
                              tooltip: 'Minimize'.tr,
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () async {
                                await windowManager.close();
                              },
                              hoverColor: Colors.red,
                              tooltip: 'Close'.tr,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Horizontal Divider
                  const Divider(height: 1, thickness: 1, color: Colors.grey),
                  // Content Area
                  Expanded(
                    child: Obx(() {
                      if (controller.openTabs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.dashboard_customize, size: 100, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text('Welcome to System Dashboard', 
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                              const SizedBox(height: 8),
                              Text('Select a module from the side menu to get started.', 
                                style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
                            ],
                          ),
                        );
                      }
                      // IndexedStack enables preserving the state and layout of open features
                      // so when switching back and forth, they don't rebuild or lose form inputs.
                      return IndexedStack(
                        index: controller.activeTabIndex.value,
                        children: controller.openTabs.map((t) => t.view).toList(),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
