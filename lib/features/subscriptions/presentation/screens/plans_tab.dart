import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscriptions_controller.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class PlansTab extends GetView<SubscriptionsController> {
  const PlansTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Available Plans', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showAddPlanDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Plan'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Obx(() {
              if (controller.isLoadingPlans.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.plans.isEmpty) {
                return const Center(child: Text('No plans available.'));
              }
              return ListView.builder(
                itemCount: controller.plans.length,
                itemBuilder: (context, index) {
                  final plan = controller.plans[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(plan.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${plan.displayName}\nUsers: ${plan.maxUsers} | Branches: ${plan.maxBranches}'),
                      trailing: Text('\$${plan.monthlyPrice.toStringAsFixed(2)} / mo', style: const TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showAddPlanDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final displayNameCtrl = TextEditingController();
    final monthlyPriceCtrl = TextEditingController();
    final annualPriceCtrl = TextEditingController();
    final maxUsersCtrl = TextEditingController();
    final maxBranchesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: const Text('Add New Plan'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(controller: nameCtrl, label: 'Name', hint: 'Basic'),
                const SizedBox(height: 12),
                CustomTextField(controller: displayNameCtrl, label: 'Display Name', hint: 'Basic Plan'),
                const SizedBox(height: 12),
                CustomTextField(controller: monthlyPriceCtrl, label: 'Monthly Price', hint: '0.00', keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                CustomTextField(controller: annualPriceCtrl, label: 'Annual Price', hint: '0.00', keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                CustomTextField(controller: maxUsersCtrl, label: 'Max Users', hint: '10', keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                CustomTextField(controller: maxBranchesCtrl, label: 'Max Branches', hint: '1', keyboardType: TextInputType.number),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                controller.createPlan(
                  name: nameCtrl.text,
                  displayName: displayNameCtrl.text,
                  monthlyPrice: double.tryParse(monthlyPriceCtrl.text) ?? 0.0,
                  annualPrice: double.tryParse(annualPriceCtrl.text) ?? 0.0,
                  maxUsers: int.tryParse(maxUsersCtrl.text) ?? 0,
                  maxBranches: int.tryParse(maxBranchesCtrl.text) ?? 0,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
