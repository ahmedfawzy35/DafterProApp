import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter/services.dart';
import '../controllers/user_controller.dart';
import '../../../../routes/app_routes.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  final UserController controller = Get.find<UserController>();

  @override
  void initState() {
    super.initState();
    if (Get.arguments != null && Get.arguments['companyId'] != null) {
      final companyId = Get.arguments['companyId'].toString();
      controller.fetchCompanyUsers(companyId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Company Users'.tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Get.toNamed(Routes.USER_FORM, arguments: {'companyId': controller.currentCompanyId}),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Users...'.tr,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: controller.searchUsers,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredUsersList.isEmpty) {
                return Center(child: Text('No users found.'.tr));
              }

              return AnimationLimiter(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.filteredUsersList.length,
                  itemBuilder: (context, index) {
                    final user = controller.filteredUsersList[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: FadeInAnimation(
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(child: Text(user.fullName[0].toUpperCase())),
                              title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${user.email} • ${user.role}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: user.isActive ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      user.isActive ? 'Active'.tr : 'Inactive'.tr,
                                      style: TextStyle(color: user.isActive ? Colors.green : Colors.red, fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PopupMenuButton<String>(
                                    onSelected: (val) {
                                      if (val == 'edit') {
                                        Get.toNamed(Routes.USER_FORM, arguments: {'user': user, 'companyId': controller.currentCompanyId});
                                      } else if (val == 'permissions') {
                                        Get.toNamed(Routes.USER_PERMISSIONS, arguments: {'user': user});
                                      } else if (val == 'delete') {
                                        HapticFeedback.heavyImpact();
                                        controller.deleteUser(user.id);
                                      }
                                    },
                                    itemBuilder: (ctx) => [
                                      PopupMenuItem(value: 'edit', child: Text('Edit'.tr)),
                                      PopupMenuItem(value: 'permissions', child: Text('Permissions'.tr)),
                                      PopupMenuItem(value: 'delete', child: Text('Delete'.tr, style: const TextStyle(color: Colors.red))),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
