import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../../core/base/view_state.dart';
import '../../../../core/base/ui_event.dart';
import '../../../../core/widgets/permission_guard.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/utils/error_handler.dart';
import '../controllers/system_companies_controller.dart';

class SystemCompaniesListScreen extends StatefulWidget {
  const SystemCompaniesListScreen({super.key});

  @override
  State<SystemCompaniesListScreen> createState() =>
      _SystemCompaniesListScreenState();
}

class _SystemCompaniesListScreenState
    extends State<SystemCompaniesListScreen> {
  late final SystemCompaniesController controller;
  StreamSubscription<UIEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    controller = Get.find<SystemCompaniesController>();
    _eventSub = controller.events.listen(_handleEvent);
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }

  void _handleEvent(UIEvent event) {
    if (!mounted) return;
    switch (event) {
      case ShowSnackbar():
        Get.snackbar(
          event.title ?? '',
          event.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      case ErrorEvent():
        ErrorHandler.show(event.failure);
      case NavigateTo():
        event.offAll
            ? Get.offAllNamed(event.route, arguments: event.arguments)
            : Get.toNamed(event.route, arguments: event.arguments);
      case PopEvent():
        Get.back();
      case ShowDialogEvent():
        Get.dialog(event.dialog);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Companies Management'),
        actions: [
          PermissionGuard(
            hasAnyPermission: [AppPermissions.platformCompaniesManage],
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline, size: 28),
              onPressed: controller.navigateToAddCompany,
              tooltip: 'Add New Company',
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: controller.onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by internal name or tax ID...',
                prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
          ),

          // Companies List
          Expanded(
            child: Obx(() {
              final st = controller.state.value;

              if (st is Loading<List<Company>> && controller.companies.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (st is Error<List<Company>> && controller.companies.isEmpty) {
                return Center(child: Text((st).message));
              }

              if (controller.companies.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.business_center_outlined,
                          size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No companies found.',
                          style: TextStyle(
                              fontSize: 18, color: Colors.grey.shade600)),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchCompanies,
                child: AnimationLimiter(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    itemCount: controller.companies.length,
                    itemBuilder: (context, index) {
                      final company = controller.companies[index];
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: _buildCompanyCard(context, company),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyCard(BuildContext context, Company company) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => controller.navigateToCompanyOperations(company),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
                    radius: 24,
                    child: Text(
                      company.name?.substring(0, 1).toUpperCase() ?? '?',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                          fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company.name ?? 'Unknown Company',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.tag, size: 14, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              company.taxId ?? 'No Tax ID',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Quick Actions
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (value == 'edit') {
                        controller.navigateToEditCompany(company);
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context, company);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: PermissionGuard(
                          hasAnyPermission: [AppPermissions.platformCompaniesManage],
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 18, color: Colors.blueAccent),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: PermissionGuard(
                          hasAnyPermission: [AppPermissions.platformCompaniesManage],
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 18, color: Colors.redAccent),
                              SizedBox(width: 8),
                              Text('Delete',
                                  style: TextStyle(color: Colors.redAccent)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              // Extras Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusChip(
                    company.hasBranches ? 'Multi-branch' : 'Single-branch',
                    company.hasBranches ? Colors.purple : Colors.grey,
                  ),
                  _buildStatusChip(
                    company.manageInventory
                        ? 'Inventory Active'
                        : 'No Inventory',
                    company.manageInventory ? Colors.teal : Colors.grey,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Company company) {
    Get.defaultDialog(
      title: 'Delete Company',
      titleStyle:
          const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
      middleText:
          'Are you sure you want to delete ${company.name}? This action cannot be undone.',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      cancelTextColor: Colors.black87,
      onConfirm: () {
        Get.back();
        controller.deleteCompany(company.id);
      },
    );
  }
}
