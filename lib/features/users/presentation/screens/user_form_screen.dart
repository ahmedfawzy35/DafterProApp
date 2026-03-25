import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import '../controllers/user_controller.dart';
import '../../../../core/entities/user.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final UserController controller = Get.find<UserController>();

  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _roleController = TextEditingController();
  final _passwordController = TextEditingController();

  User? _editingUser;
  String? _companyId;
  String? _selectedBranchId;
  bool _isViewMode = false;

  @override
  void initState() {
    super.initState();
    // Fetch available roles and branches
    if (controller.availableRoles.isEmpty) controller.fetchAvailableRoles();
    if (controller.availableBranches.isEmpty) controller.fetchAvailableBranches();

    if (Get.arguments != null) {
      _companyId = Get.arguments['companyId']?.toString();
      if (Get.arguments['user'] != null) {
        _editingUser = Get.arguments['user'] as User;
        _userNameController.text = _editingUser!.userName;
        _emailController.text = _editingUser!.email ?? '';
        _roleController.text = _editingUser!.role;
        _selectedBranchId = _editingUser!.branchId?.toString();
        _isViewMode = false; // يفتح مباشرة في وضع التعديل
      }
    }
  }

  void _save() {
    if (_emailController.text.trim().isEmpty ||
        !GetUtils.isEmail(_emailController.text.trim())) {
      Get.snackbar('Error', 'Valid email is required'.tr,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_roleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Role is required'.tr,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_editingUser == null) {
      final p = _passwordController.text;
      if (p.isEmpty ||
          p.length < 8 ||
          !p.contains(RegExp(r'[A-Z]')) ||
          !p.contains(RegExp(r'[0-9]'))) {
        Get.snackbar(
          'Error',
          'Password must be 8+ chars and contain uppercase/numbers'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    HapticFeedback.mediumImpact();

    final user = User(
      id: _editingUser?.id ?? '',
      email: _emailController.text.trim(),
      name: _userNameController.text.trim().isNotEmpty
          ? _userNameController.text.trim()
          : null,
      roles: [_roleController.text.trim()],
      companyId: _companyId,
      branchId: _selectedBranchId,
    );

    if (_editingUser == null) {
      controller.createUser(user, _passwordController.text);
    } else {
      controller.updateUser(user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editingUser == null ? 'Create User'.tr : 'User Details'.tr),
        actions: [
          if (_editingUser != null)
            IconButton(
              icon: Icon(_isViewMode ? Icons.edit : Icons.visibility),
              onPressed: () {
                setState(() {
                  _isViewMode = !_isViewMode;
                });
              },
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isViewMode ? _buildViewMode() : _buildEditMode(isRtl),
        ),
      ),
    );
  }

  Widget _buildViewMode() {
    return Column(
      key: const ValueKey('viewMode'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CircleAvatar(
          radius: 50,
          child: Text(
            (_editingUser!.fullName)[0].toUpperCase(),
            style: const TextStyle(fontSize: 40),
          ),
        ),
        const SizedBox(height: 24),
        _infoRow('Username'.tr, _editingUser!.userName.isNotEmpty ? _editingUser!.userName : 'N/A'),
        _infoRow('Email'.tr, _editingUser!.email ?? 'N/A'),
        _infoRow('Roles'.tr, _editingUser!.roles?.join(', ') ?? 'N/A'),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  Widget _buildEditMode(bool isRtl) {
    return Column(
      key: const ValueKey('editMode'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Column(
            children: [
              CustomTextField(
                controller: _userNameController,
                label: 'Username'.tr,
                hint: 'john_doe',
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                label: 'Email'.tr,
                hint: 'example@domain.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              Obx(() {
                 final roleValue = _roleController.text.isNotEmpty && controller.availableRoles.contains(_roleController.text) 
                    ? _roleController.text 
                    : null;
                 return DropdownButtonFormField<String>(
                   key: ValueKey('role_\${controller.availableRoles.length}'),
                   initialValue: roleValue,
                decoration: InputDecoration(
                  labelText: 'Role'.tr,
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                hint: Text('Select Role'.tr),
                items: controller.availableRoles.map((role) {
                  return DropdownMenuItem<String>(
                    value: role,
                    child: Text(role),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) _roleController.text = val;
                },
                validator: (val) => val == null || val.isEmpty ? 'Role is required'.tr : null,
              );}),
              const SizedBox(height: 16),
              Obx(() {
                 final branchValue = _selectedBranchId != null && controller.availableBranches.any((b) => b['id']?.toString() == _selectedBranchId)
                    ? _selectedBranchId
                    : null;
                 return DropdownButtonFormField<String>(
                   key: ValueKey('branch_\${controller.availableBranches.length}'),
                   initialValue: branchValue,
                decoration: InputDecoration(
                  labelText: 'Branch'.tr,
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                hint: Text('Select Branch'.tr),
                items: controller.availableBranches.map((branch) {
                  final id = branch['id']?.toString() ?? '';
                  final name = branch['name'] ?? branch['branchName'] ?? branch['nameAr'] ?? 'Branch $id';
                  return DropdownMenuItem<String>(
                    value: id,
                    child: Text(name),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() { _selectedBranchId = val; });
                },
              );}),
              if (_editingUser == null) ...[
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  label: 'Password'.tr,
                  hint: '••••••••',
                  isPassword: true,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        Obx(() => PrimaryButton(
              text: 'Save User'.tr,
              isLoading: controller.isOperationLoading.value,
              onPressed: _save,
            )),
      ],
    );
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _roleController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
