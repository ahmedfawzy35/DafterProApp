import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../companies/domain/entities/company.dart';
import '../controllers/company_operations_controller.dart';
import '../../../users/presentation/controllers/user_controller.dart';
import '../../../../routes/app_routes.dart';

class SystemCompanyOperationsScreen extends GetView<CompanyOperationsController> {
  const SystemCompanyOperationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (controller.company.value == null) {
      return const Scaffold(body: Center(child: Text('Error: No Company Loaded')));
    }

    final company = controller.company.value!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${company.name} - Operations Hub'),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _buildCompanyHeader(context, company),
            const TabBar(
              labelColor: Colors.blueAccent,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blueAccent,
              tabs: [
                Tab(icon: Icon(Icons.people), text: 'User Management'),
                Tab(icon: Icon(Icons.subscriptions), text: 'Subscriptions'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildUsersTab(context, company),
                  _buildSubscriptionsTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanyHeader(BuildContext context, Company company) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
            child: Text(
              company.name?.substring(0, 1).toUpperCase() ?? '?',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company.name ?? 'Unnamed Company',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.business_center, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(company.businessType ?? 'N/A', style: const TextStyle(color: Colors.grey)),
                    const SizedBox(width: 16),
                    const Icon(Icons.tag, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(company.taxId ?? 'No Tax ID', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          Obx(() {
            final subStatus = controller.subscriptionStatus.value;
            final isActive = subStatus.toLowerCase() == 'active';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isActive ? Colors.green : Colors.orange),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(isActive ? Icons.check_circle : Icons.warning, size: 18,
                      color: isActive ? Colors.green : Colors.orange),
                  const SizedBox(width: 8),
                  Text('Plan: $subStatus',
                      style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? Colors.green : Colors.orange)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUsersTab(BuildContext context, Company company) {
    // الحصول على UserController وتمرير companyId لجلب مستخدمي الشركة
    final userController = Get.find<UserController>();

    // جلب المستخدمين عند بناء التابة إذا لم تُجلب بعد
    if (userController.currentCompanyId != company.id.toString()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        userController.fetchCompanyUsers(company.id.toString());
      });
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Company Users', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => Get.toNamed(
                  Routes.USER_FORM,
                  arguments: {'companyId': company.id.toString()},
                ),
                icon: const Icon(Icons.person_add),
                label: const Text('Add User'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search users...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onChanged: userController.searchUsers,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Obx(() {
            if (userController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (userController.filteredUsersList.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text('No users found for this company.', style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: userController.filteredUsersList.length,
              itemBuilder: (context, index) {
                final user = userController.filteredUsersList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        (user.userName.isNotEmpty ? user.userName : (user.email ?? '?'))[0].toUpperCase(),
                      ),
                    ),
                    title: Text(
                      user.userName.isNotEmpty ? user.userName : (user.email ?? 'Unknown User'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      [
                        if (user.email != null) user.email!,
                        if (user.roles?.isNotEmpty == true) user.roles!.join(', '),
                      ].join(' • '),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (val) {
                        if (val == 'edit') {
                          Get.toNamed(Routes.USER_FORM, arguments: {
                            'user': user,
                            'companyId': company.id.toString(),
                          });
                        } else if (val == 'permissions') {
                          Get.toNamed(Routes.USER_PERMISSIONS, arguments: {'user': user});
                        } else if (val == 'delete') {
                          userController.deleteUser(user.id);
                        }
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'permissions', child: Text('Permissions')),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSubscriptionsTab(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subscription Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => controller.showAddSubscriptionDialog(),
                icon: const Icon(Icons.workspace_premium),
                label: const Text('Add / Extend Plan'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoadingSubscriptions.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.subscriptions.isEmpty) {
              return const Center(child: Text('No subscription history found.'));
            }

            return ListView.builder(
              itemCount: controller.subscriptions.length,
              itemBuilder: (context, index) {
                final sub = controller.subscriptions[index];
                final features = (sub['enabledFeatures'] as List?)?.cast<String>() ?? [];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.card_membership, color: Colors.amber, size: 32),
                        title: Text(sub['planName'] ?? 'Custom Plan',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Valid until: ${sub['endDate']}'),
                            if (sub['daysRemaining'] != null)
                              Text('${sub['daysRemaining']} days remaining',
                                  style: TextStyle(
                                    color: (sub['daysRemaining'] as int) < 30
                                        ? Colors.orange
                                        : Colors.green,
                                  )),
                          ],
                        ),
                        trailing: sub['isActive'] == true
                            ? ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    foregroundColor: Colors.white),
                                onPressed: () => controller.cancelSubscription(sub['id']),
                                child: const Text('Cancel Plan'),
                              )
                            : const Text('Expired',
                                style: TextStyle(color: Colors.red)),
                      ),
                      if (features.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: features
                                .map((f) => Chip(
                                      label: Text(f, style: const TextStyle(fontSize: 11)),
                                      backgroundColor: Colors.blue.withValues(alpha: 0.1),
                                    ))
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
