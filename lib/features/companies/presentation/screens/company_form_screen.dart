import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/company_controller.dart';
import '../../domain/entities/company.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class CompanyFormScreen extends StatefulWidget {
  const CompanyFormScreen({super.key});

  @override
  State<CompanyFormScreen> createState() => _CompanyFormScreenState();
}

class _CompanyFormScreenState extends State<CompanyFormScreen> {
  final CompanyController controller = Get.find<CompanyController>();
  
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _commercialRegistryController = TextEditingController();
  
  bool _hasBranches = false;
  bool _manageInventory = false;
  Company? _editingCompany;

  @override
  void initState() {
    super.initState();
    _editingCompany = controller.myCompany.value;
    if (_editingCompany != null) {
      _nameController.text = _editingCompany!.name ?? '';
      _addressController.text = _editingCompany!.address ?? '';
      _businessTypeController.text = _editingCompany!.businessType ?? '';
      _taxIdController.text = _editingCompany!.taxId ?? '';
      _commercialRegistryController.text = _editingCompany!.commercialRegistry ?? '';
      _hasBranches = _editingCompany!.hasBranches;
      _manageInventory = _editingCompany!.manageInventory;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _businessTypeController.dispose();
    _taxIdController.dispose();
    _commercialRegistryController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      Get.snackbar('Validation Error', 'Company name is required.', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final company = Company(
      id: _editingCompany?.id ?? 0,
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      businessType: _businessTypeController.text.trim(),
      hasBranches: _hasBranches,
      manageInventory: _manageInventory,
      taxId: _taxIdController.text.trim(),
      commercialRegistry: _commercialRegistryController.text.trim(),
    );

    controller.saveCompany(company);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editingCompany != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Company Information' : 'Register New Company'),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _nameController,
                  label: 'Company Name *',
                  hint: 'e.g., DafterPro LLC',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _businessTypeController,
                  label: 'Business Type',
                  hint: 'e.g., Retail, SaaS, Wholesale',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _addressController,
                  label: 'Physical Address',
                  hint: 'e.g., 123 Main St, Tech City',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _taxIdController,
                  label: 'Tax ID',
                  hint: 'e.g., TAX-1234567890',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _commercialRegistryController,
                  label: 'Commercial Registry',
                  hint: 'e.g., CR-0987654321',
                ),
                const SizedBox(height: 24),
                SwitchListTile(
                  title: const Text('Company Has Branches?', style: TextStyle(fontWeight: FontWeight.w600)),
                  value: _hasBranches,
                  onChanged: (val) => setState(() => _hasBranches = val),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: Theme.of(context).primaryColor,
                ),
                SwitchListTile(
                  title: const Text('Manage Inventory?', style: TextStyle(fontWeight: FontWeight.w600)),
                  value: _manageInventory,
                  onChanged: (val) => setState(() => _manageInventory = val),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 48),
                PrimaryButton(
                  text: isEdit ? 'Save Changes' : 'Register Company',
                  onPressed: _save,
                ),
              ],
            ),
          ),
          Obx(() => controller.isSaving.value ? const LoadingOverlay() : const SizedBox.shrink()),
        ],
      ),
    );
  }
}
