import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/user_controller.dart';
import '../../../../core/entities/user.dart';

/// شاشة إدارة أدوار المستخدم
/// تجلب قائمة الأدوار الحقيقية من: GET /api/v1/Roles
/// وتحفظها عبر: PUT /api/v1/users/{id}/roles
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  final UserController controller = Get.find<UserController>();
  User? _user;
  late Set<String> _selectedRoles;

  @override
  void initState() {
    super.initState();
    if (Get.arguments != null && Get.arguments['user'] != null) {
      _user = Get.arguments['user'] as User;
      // ✅ أدوار المستخدم الحالية — حقيقية من السيرفر (مُرسَلة مع بيانات المستخدم)
      _selectedRoles = Set<String>.from(_user!.roles ?? []);
    } else {
      _selectedRoles = {};
    }
    // جلب قائمة الأدوار المتاحة من السيرفر
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchAvailableRoles();
    });
  }

  void _saveRoles() {
    if (_user != null) {
      controller.updateUserPermissions(_user!.id, _selectedRoles.toList());
    }
  }

  // ألوان وأيقونات لكل دور
  Color _roleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.blue;
      case 'hr':
        return Colors.green;
      case 'accountant':
        return Colors.orange;
      case 'cashier':
        return Colors.purple;
      case 'viewer':
        return Colors.grey;
      default:
        return Colors.teal;
    }
  }

  IconData _roleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'hr':
        return Icons.people;
      case 'accountant':
        return Icons.account_balance_wallet;
      case 'cashier':
        return Icons.point_of_sale;
      case 'viewer':
        return Icons.visibility;
      default:
        return Icons.verified_user;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(
        body: Center(child: Text('خطأ: لم يتم تمرير بيانات المستخدم.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('أدوار: ${_user!.fullName}'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── رأس الصفحة ─────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor:
                      Theme.of(context).primaryColor.withValues(alpha: 0.15),
                  child: Text(
                    _user!.fullName[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_user!.fullName,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      if (_user!.email != null)
                        Text(_user!.email!,
                            style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.blue.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '${_selectedRoles.length}/${controller.availableRoles.length} أدوار',
                        style: const TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.w600),
                      ),
                    )),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.cloud_done, size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  'الأدوار مجلوبة من السيرفر — اختر الأدوار المطلوبة:',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          // ── قائمة الأدوار ────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isLoadingRoles.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.availableRoles.isEmpty) {
                return const Center(
                    child: Text('لا توجد أدوار متاحة في النظام.'));
              }
              return ListView.separated(
                itemCount: controller.availableRoles.length,
                separatorBuilder: (_, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final roleName = controller.availableRoles[index];
                  final isSelected = _selectedRoles.contains(roleName);
                  final color = _roleColor(roleName);

                  return StatefulBuilder(
                    builder: (context, setTileState) => CheckboxListTile(
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedRoles.add(roleName);
                          } else {
                            _selectedRoles.remove(roleName);
                          }
                        });
                      },
                      secondary: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.12),
                        child: Icon(_roleIcon(roleName),
                            color: color, size: 20),
                      ),
                      title: Text(
                        roleName,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? color : null,
                        ),
                      ),
                      activeColor: color,
                      selected: isSelected,
                      selectedTileColor: color.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  );
                },
              );
            }),
          ),
          // ── زر الحفظ ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(() => ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: controller.isOperationLoading.value
                      ? null
                      : _saveRoles,
                  icon: controller.isOperationLoading.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save),
                  label: const Text(
                    'حفظ الأدوار',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                )),
          ),
        ],
      ),
    );
  }
}
