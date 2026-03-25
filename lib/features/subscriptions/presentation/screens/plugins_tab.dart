import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/subscriptions_controller.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class PluginsTab extends GetView<SubscriptionsController> {
  const PluginsTab({super.key});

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
              const Text('Available Plugins', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showAddPluginDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Plugin'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Obx(() {
              if (controller.isLoadingPlugins.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.plugins.isEmpty) {
                return const Center(child: Text('No plugins available.'));
              }
              return GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 3,
                ),
                itemCount: controller.plugins.length,
                itemBuilder: (context, index) {
                  final plugin = controller.plugins[index];
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Center(
                      child: ListTile(
                        leading: const Icon(Icons.extension, color: Colors.purple),
                        title: Text(plugin.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('\$${plugin.price.toStringAsFixed(2)}'),
                      ),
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

  void _showAddPluginDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: const Text('Add New Plugin'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(controller: nameCtrl, label: 'Plugin Name', hint: 'Plugin Name'),
              const SizedBox(height: 12),
              CustomTextField(controller: priceCtrl, label: 'Price', hint: '0.00', keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final price = double.tryParse(priceCtrl.text) ?? 0.0;
                controller.createPlugin(nameCtrl.text, price);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
