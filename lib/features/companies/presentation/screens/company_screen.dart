import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/company_controller.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/error_view.dart';

class CompanyScreen extends GetView<CompanyController> {
  const CompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Company'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchMyCompany(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isFetching.value && controller.myCompany.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.myCompany.value == null) {
          if (controller.error.isNotEmpty) {
            return ErrorView(
              message: controller.error.value,
              onRetry: controller.fetchMyCompany,
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.business_outlined, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                const Text('You have not set up a company yet.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed(Routes.COMPANY_FORM),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Company'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        final company = controller.myCompany.value!;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 0,
                color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                        child: Text(
                          company.name?.substring(0, 1).toUpperCase() ?? '?',
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(company.name ?? 'Unnamed Company', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(company.businessType ?? 'No Business Type Specified', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      _buildInfoRow('Address', company.address ?? 'Not provided', Icons.location_on_outlined),
                      const SizedBox(height: 12),
                      _buildInfoRow('Tax ID', company.taxId ?? 'Not provided', Icons.analytics_outlined),
                      const SizedBox(height: 12),
                      _buildInfoRow('Comm. Registry', company.commercialRegistry ?? 'Not provided', Icons.assignment_outlined),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildFeatureChip('Branches', company.hasBranches, context),
                          _buildFeatureChip('Inventory', company.manageInventory, context),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => Get.toNamed(Routes.COMPANY_FORM),
                icon: const Icon(Icons.edit),
                label: const Text('Edit Company Profile'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureChip(String label, bool isActive, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isActive ? Colors.green.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isActive ? Icons.check_circle : Icons.cancel, size: 16, color: isActive ? Colors.green : Colors.grey),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: isActive ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
