import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../../core/base/view_state.dart';
import '../../../../core/base/ui_event.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/utils/error_handler.dart';
import '../controllers/company_operations_controller.dart';
import '../../../users/presentation/controllers/user_controller.dart';
import '../../../../routes/app_routes.dart';
import '../models/company_operations_view_model.dart';
import '../models/subscription_status_tone.dart';
import '../widgets/assign_subscription_dialog.dart';
import '../../../../core/widgets/permission_guard.dart';
import '../../../branches/presentation/screens/branches_list_screen.dart';

class SystemCompanyOperationsScreen extends StatefulWidget {
  const SystemCompanyOperationsScreen({super.key});

  @override
  State<SystemCompanyOperationsScreen> createState() =>
      _SystemCompanyOperationsScreenState();
}

class _SystemCompanyOperationsScreenState
    extends State<SystemCompanyOperationsScreen> {
  late final CompanyOperationsController controller;
  StreamSubscription<UIEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CompanyOperationsController>();
    _eventSub = controller.events.listen(_handleEvent);
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }

  /// Resolves the actual [Color] from the semantic [SubscriptionStatusTone].
  /// Color decisions live in the screen — not in the ViewModel or Mapper.
  Color _toneColor(SubscriptionStatusTone tone) =>
      tone == SubscriptionStatusTone.active ? Colors.green : Colors.red;

  void _handleEvent(UIEvent event) {
    if (!mounted) return;
    switch (event) {
      case ShowSnackbar():
        // Do not show snackbar again if it is already open containing this text, to avoid spam
        if (Get.isSnackbarOpen) {
          // GetX limits how easily we can intercept existing snackbars,
          // but generally, avoiding simultaneous identical snackbars is best.
          // For now, we'll just prevent showing a new snackbar if one is already open.
          return;
        }
        Get.snackbar(
          event.title ?? '',
          event.message,
          backgroundColor: event.backgroundColor,
          colorText: event.textColor,
          snackPosition: SnackPosition.BOTTOM,
        );
      case ErrorEvent():
        ErrorHandler.show(event.failure);
      case OpenAssignSubscriptionDialogEvent():
        // Screen constructs the widget; controller never touches widgets.
        Get.dialog(
          AssignSubscriptionDialog(
            companyName: event.companyName,
            plans: event.plans,
            plugins: event.plugins,
            onAssign: (planId, pluginIds) =>
                controller.assignSubscription(planId, pluginIds),
          ),
        );
      case ShowDialogEvent():
        Get.dialog(event.dialog);
      case PopEvent():
        Get.back();
      case NavigateTo():
        event.offAll
            ? Get.offAllNamed(event.route, arguments: event.arguments)
            : Get.toNamed(event.route, arguments: event.arguments);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final company = controller.company.value;
      if (company == null) {
        return const Scaffold(
            body: Center(child: Text('Error: No Company Loaded')));
      }

      return Scaffold(
        appBar: AppBar(
          title: Text('${company.name} - Operations Hub'),
        ),
        body: DefaultTabController(
          length: 3,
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
                  Tab(icon: Icon(Icons.store), text: 'Branches'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildUsersTab(context, company),
                    _buildSubscriptionsTab(context),
                    _buildBranchesTab(context, company),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCompanyHeader(BuildContext context, Company company) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor:
                Theme.of(context).primaryColor.withValues(alpha: 0.2),
            child: Text(
              company.name?.substring(0, 1).toUpperCase() ?? '?',
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company.name ?? 'Unnamed Company',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.business_center,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(company.businessType ?? 'N/A',
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(width: 16),
                    const Icon(Icons.tag, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(company.taxId ?? 'No Tax ID',
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          Obx(() {
            final st = controller.state.value;
            if (st is! Success<CompanyOperationsViewModel>) {
              return const SizedBox.shrink();
            }
            final vm = st.data;
            final color = _toneColor(vm.statusTone);
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                      vm.isActive ? Icons.check_circle : Icons.warning,
                      size: 18,
                      color: color),
                  const SizedBox(width: 8),
                  Text('Plan: ${vm.planName}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: color)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUsersTab(BuildContext context, Company company) {
    final userController = Get.find<UserController>();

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
              const Text('Company Users',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              PermissionGuard(
                hasAnyPermission: const [AppPermissions.platformUsersManage],
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(
                    Routes.USER_FORM,
                    arguments: {'companyId': company.id.toString()},
                  ),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add User'),
                ),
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
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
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
                    const Icon(Icons.people_outline,
                        size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text('No users found for this company.',
                        style: TextStyle(color: Colors.grey[600])),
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
                        (user.userName.isNotEmpty
                                ? user.userName
                                : (user.email ?? '?'))[0]
                            .toUpperCase(),
                      ),
                    ),
                    title: Text(
                      user.userName.isNotEmpty
                          ? user.userName
                          : (user.email ?? 'Unknown User'),
                      style:
                          const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      [
                        if (user.email != null) user.email!,
                        if (user.roles?.isNotEmpty == true)
                          user.roles!.join(', '),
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
                          Get.toNamed(Routes.USER_PERMISSIONS,
                              arguments: {'user': user});
                        } else if (val == 'delete') {
                          userController.deleteUser(user.id);
                        }
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                            value: 'edit',
                            child: PermissionGuard(
                              hasAnyPermission: [AppPermissions.platformUsersManage],
                              child: Text('Edit'),
                            )),
                        const PopupMenuItem(
                            value: 'permissions',
                            child: PermissionGuard(
                              // Using platformUsersManage for general management of users.
                              hasAnyPermission: [AppPermissions.platformUsersManage],
                              child: Text('Permissions'),
                            )),
                        const PopupMenuItem(
                          value: 'delete',
                          child: PermissionGuard(
                            hasAnyPermission: [AppPermissions.platformUsersManage],
                            child: Text('Delete',
                                style:
                                    TextStyle(color: Colors.red)),
                          ),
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
              const Text('Subscription Management',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              PermissionGuard(
                hasAnyPermission: const [AppPermissions.platformSubscriptionsManage],
                child: ElevatedButton.icon(
                  onPressed: controller.showAssignSubscriptionDialog,
                  icon: const Icon(Icons.workspace_premium),
                  label: const Text('Add / Extend Plan'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            final st = controller.state.value;

            if (st is Loading<CompanyOperationsViewModel>) {
              return const Center(child: CircularProgressIndicator());
            }

            if (st is Error<CompanyOperationsViewModel>) {
              return Center(child: Text(st.message));
            }

            if (st is! Success<CompanyOperationsViewModel>) {
              return const Center(
                  child: Text('No subscription data yet.'));
            }

            final vm = st.data;
            final statusColor = _toneColor(vm.statusTone);

            return ListView(
              children: [
                Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.card_membership,
                            color: Colors.amber, size: 32),
                        title: Text(vm.planName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Valid until: ${vm.expiryLabel}'),
                            Text(
                              vm.daysRemainingLabel,
                              style: TextStyle(
                                color: vm.daysRemaining < 30
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                        trailing: vm.isActive
                            ? PermissionGuard(
                                hasAnyPermission: const [AppPermissions.platformSubscriptionsManage],
                                fallback: Text(vm.statusLabel,
                                    style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.bold)),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white),
                                  onPressed:
                                      controller.cancelSubscription,
                                  child: const Text('Cancel Plan'),
                                ),
                              )
                            : Text(vm.statusLabel,
                                style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold)),
                      ),
                      if (vm.featureNames.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 16, right: 16, bottom: 12),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: vm.featureNames
                                .map((f) => Chip(
                                      label: Text(f,
                                          style: const TextStyle(
                                              fontSize: 11)),
                                      backgroundColor: Colors.blue
                                          .withValues(alpha: 0.1),
                                    ))
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
  Widget _buildBranchesTab(BuildContext context, Company company) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Company Branches',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const Text('Inspection Mode',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        const Expanded(
          child: BranchesListScreen(isInspectionMode: true),
        ),
      ],
    );
  }
}
