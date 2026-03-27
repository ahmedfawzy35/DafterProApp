import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/base/view_state.dart';
import '../../../../core/base/ui_event.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/widgets/permission_guard.dart';
import '../../../../routes/app_routes.dart';
import '../../domain/entities/branch.dart';
import '../controllers/branches_controller.dart';
import 'branch_form_screen.dart';

class BranchesListScreen extends StatefulWidget {
  final bool isInspectionMode;

  const BranchesListScreen({
    super.key,
    this.isInspectionMode = false,
  });

  @override
  State<BranchesListScreen> createState() => _BranchesListScreenState();
}

class _BranchesListScreenState extends State<BranchesListScreen> {
  late final BranchesController controller;
  StreamSubscription<UIEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    // Ensure the controller is registered via the Binding or manually initialized correctly
    if (Get.isRegistered<BranchesController>()) {
      controller = Get.find<BranchesController>();
    } else {
      // For system inspection or contextual injection fallback
      Get.lazyPut(() => BranchesController(
            getBranches: Get.find(),
            getBranchById: Get.find(),
            createBranch: Get.find(),
            updateBranch: Get.find(),
            deleteBranch: Get.find(),
          ));
      controller = Get.find<BranchesController>();
      controller.fetchBranches();
    }
    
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
        if (!Get.isSnackbarOpen) {
          Get.snackbar(
            event.title ?? '',
            event.message,
            backgroundColor: event.backgroundColor ?? Colors.green,
            colorText: event.textColor ?? Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      case ErrorEvent():
        ErrorHandler.show(event.failure);
      case ShowDialogEvent():
        Get.dialog(event.dialog);
      case PopEvent():
        Get.back();
      case NavigateTo():
        event.offAll
            ? Get.offAllNamed(event.route, arguments: event.arguments)
            : Get.toNamed(event.route, arguments: event.arguments);
      default:
        break;
    }
  }

  void _openBranchForm([Branch? branch]) {
    if (widget.isInspectionMode) {
      Get.dialog(BranchFormScreen(isDialog: true, branch: branch), barrierDismissible: false);
    } else {
      Get.toNamed(Routes.BRANCH_FORM, arguments: {'branch': branch});
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaffoldBody = Column(
      children: [
        if (widget.isInspectionMode)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('إدارة الفروع', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                PermissionGuard(
                  hasAnyPermission: const [AppPermissions.settingsBranches],
                  child: ElevatedButton.icon(
                    onPressed: () => _openBranchForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة فرع جديد'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Branches', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                PermissionGuard(
                  hasAnyPermission: const [AppPermissions.settingsBranches],
                  child: ElevatedButton.icon(
                    onPressed: () => _openBranchForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Branch'),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: Obx(() {
            final st = controller.state.value;

            if (st is Loading<List<Branch>>) {
              return const Center(child: CircularProgressIndicator());
            }

            if (st is Error<List<Branch>>) {
              return Center(child: Text(st.message));
            }

            if (st is Success<List<Branch>>) {
              final branches = st.data;

              if (branches.isEmpty) {
                return const Center(child: Text('لا توجد فروع مضافة. / No branches found.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: branches.length,
                itemBuilder: (context, index) {
                  final branch = branches[index];
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        branch.isMain ? Icons.store : Icons.storefront,
                        color: branch.isActive ? Colors.green : Colors.grey,
                      ),
                      title: Text(branch.name ?? 'Unnamed Branch', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(branch.address ?? 'No address provided'),
                      trailing: PermissionGuard(
                        hasAnyPermission: const [AppPermissions.settingsBranches],
                        child: PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'edit') {
                              _openBranchForm(branch);
                            } else if (val == 'delete') {
                              _confirmDelete(context, branch);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('تعديل / Edit'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('حذف / Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          }),
        ),
      ],
    );

    if (widget.isInspectionMode) {
      return scaffoldBody; // Return just the column for tab view
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Branches')),
      body: scaffoldBody,
    );
  }

  void _confirmDelete(BuildContext context, Branch branch) {
    Get.defaultDialog(
      title: 'Delete Branch',
      middleText: 'Are you sure you want to delete ${branch.name}?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back(); // close dialog
        controller.deleteBranch(branch.id);
      },
    );
  }
}
