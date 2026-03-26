import 'package:flutter/material.dart';
import '../../../subscriptions/domain/entities/plan.dart';
import '../../../subscriptions/domain/entities/plugin_entity.dart';

/// Pure UI widget for assigning a subscription to a company.
/// Has ZERO knowledge of any controller. Receives choices, returns
/// raw user input (IDs) via the [onAssign] callback.
class AssignSubscriptionDialog extends StatefulWidget {
  final String companyName;
  final List<Plan> plans;
  final List<PluginEntity> plugins;
  final void Function(String planId, List<String> pluginIds) onAssign;

  const AssignSubscriptionDialog({
    super.key,
    required this.companyName,
    required this.plans,
    required this.plugins,
    required this.onAssign,
  });

  @override
  State<AssignSubscriptionDialog> createState() =>
      _AssignSubscriptionDialogState();
}

class _AssignSubscriptionDialogState extends State<AssignSubscriptionDialog> {
  late Plan _selectedPlan;
  final Set<String> _selectedPluginIds = {};

  @override
  void initState() {
    super.initState();
    _selectedPlan = widget.plans.first;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Assign Subscription to ${widget.companyName}'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            const Text(
              'Select Plan:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButton<Plan>(
              isExpanded: true,
              value: _selectedPlan,
              items: widget.plans
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text('${p.name} — \$${p.monthlyPrice}/mo'),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedPlan = val);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Plugins:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...widget.plugins.map(
              (plugin) => CheckboxListTile(
                title: Text('${plugin.name} (+\$${plugin.price})'),
                value: _selectedPluginIds.contains(plugin.id),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedPluginIds.add(plugin.id);
                    } else {
                      _selectedPluginIds.remove(plugin.id);
                    }
                  });
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            widget.onAssign(
              _selectedPlan.id,
              _selectedPluginIds.toList(),
            );
          },
          child: const Text('Assign'),
        ),
      ],
    );
  }
}
