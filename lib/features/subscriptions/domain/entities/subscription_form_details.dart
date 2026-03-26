import 'plan.dart';
import 'plugin_entity.dart';

/// Pure domain data holder for the subscription assignment form.
/// Contains ZERO UI-specific formatting or labels.
class SubscriptionFormDetails {
  final List<Plan> plans;
  final List<PluginEntity> plugins;

  const SubscriptionFormDetails({
    required this.plans,
    required this.plugins,
  });
}
