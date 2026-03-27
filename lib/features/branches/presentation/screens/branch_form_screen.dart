import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/base/view_state.dart';
import '../../domain/entities/branch.dart';
import '../controllers/branches_controller.dart';

class BranchFormScreen extends StatefulWidget {
  final bool isDialog;
  final Branch? branch;

  const BranchFormScreen({
    super.key,
    this.isDialog = false,
    this.branch,
  });

  @override
  State<BranchFormScreen> createState() => _BranchFormScreenState();
}

class _BranchFormScreenState extends State<BranchFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final BranchesController controller;
  Branch? _branch;

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isMain = false;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    controller = Get.find<BranchesController>();
    
    // Try to get branch from widget params first (popup mode), then Get.arguments (page mode)
    _branch = widget.branch;
    if (_branch == null && Get.arguments != null && Get.arguments['branch'] != null) {
      _branch = Get.arguments['branch'] as Branch;
    }

    if (_branch != null) {
      _nameController.text = _branch!.name ?? '';
      _addressController.text = _branch!.address ?? '';
      _phoneController.text = _branch!.phone ?? '';
      _isMain = _branch!.isMain;
      _isActive = _branch!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newBranch = Branch(
        id: _branch?.id ?? 0,
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        isMain: _isMain,
        isActive: _isActive,
      );

      if (_branch == null) {
        controller.createBranch(newBranch);
      } else {
        controller.updateBranch(newBranch);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _branch == null ? 'Add Branch' : 'Edit Branch';
    
    final content = Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: widget.isDialog,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Branch Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) return 'Please enter branch name';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Is Main Branch?'),
              value: _isMain,
              onChanged: (val) => setState(() => _isMain = val),
            ),
            SwitchListTile(
              title: const Text('Is Active?'),
              value: _isActive,
              onChanged: (val) => setState(() => _isActive = val),
            ),
            const SizedBox(height: 32),
            Obx(() {
              final st = controller.operationState.value;
              if (st is Loading) return const Center(child: CircularProgressIndicator());
              return ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: Text(title),
              );
            }),
          ],
        ),
      ),
    );

    if (widget.isDialog) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16),
                    child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const Divider(),
              Flexible(child: content),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: content,
    );
  }
}
