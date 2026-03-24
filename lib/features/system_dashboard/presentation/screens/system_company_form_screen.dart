import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/system_companies_controller.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class SystemCompanyFormScreen extends StatefulWidget {
  const SystemCompanyFormScreen({super.key});

  @override
  State<SystemCompanyFormScreen> createState() => _SystemCompanyFormScreenState();
}

class _SystemCompanyFormScreenState extends State<SystemCompanyFormScreen> {
  final SystemCompaniesController controller = Get.find<SystemCompaniesController>();
  final _formKey = GlobalKey<FormState>();
  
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
    // Check if arguments contain a company to edit
    if (Get.arguments != null && Get.arguments['company'] != null) {
      _editingCompany = Get.arguments['company'] as Company;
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
    if (_formKey.currentState!.validate()) {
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

      if (_editingCompany == null) {
        controller.createCompany(company);
      } else {
        controller.updateCompany(company);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editingCompany != null;
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Company Information'.tr : 'Register New Company'.tr),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   // Using Directionality for strictly adapting LTR/RTL support based on language
                   Directionality(
                    textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Company Name *'.tr,
                            hintText: 'e.g., DafterPro LLC'.tr,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty) ? 'Company name is required.'.tr : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _businessTypeController,
                          decoration: InputDecoration(
                            labelText: 'Business Type'.tr,
                            hintText: 'e.g., Retail, SaaS, Wholesale'.tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressController,
                          decoration: InputDecoration(
                            labelText: 'Physical Address'.tr,
                            hintText: 'e.g., 123 Main St, Tech City'.tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _taxIdController,
                          decoration: InputDecoration(
                            labelText: 'Tax ID'.tr,
                            hintText: 'e.g., TAX-1234567890'.tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _commercialRegistryController,
                          decoration: InputDecoration(
                            labelText: 'Commercial Registry'.tr,
                            hintText: 'e.g., CR-0987654321'.tr,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SwitchListTile(
                          title: Text('Company Has Branches?'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
                          value: _hasBranches,
                          onChanged: (val) => setState(() => _hasBranches = val),
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: Theme.of(context).primaryColor,
                        ),
                        SwitchListTile(
                          title: Text('Manage Inventory?'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
                          value: _manageInventory,
                          onChanged: (val) => setState(() => _manageInventory = val),
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  PrimaryButton(
                    text: isEdit ? 'Save Changes'.tr : 'Register Company'.tr,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
          Obx(() => controller.isSaving.value ? const LoadingOverlay() : const SizedBox.shrink()),
        ],
      ),
    );
  }
}
