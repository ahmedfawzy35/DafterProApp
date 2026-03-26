import 'package:flutter/material.dart';
import '../../features/subscriptions/domain/entities/plan.dart';
import '../../features/subscriptions/domain/entities/plugin_entity.dart';
import '../error/failures.dart';

/// Single-shot events that occur once and shouldn't be re-emitted on rebuild.
/// Replaces direct calls to Get.snackbar, Get.to, etc., inside controllers.
abstract class UIEvent {
  const UIEvent();
}

class ShowSnackbar extends UIEvent {
  final String message;
  final String? title;
  final Color? backgroundColor;
  final Color? textColor;

  const ShowSnackbar({
    required this.message,
    this.title,
    this.backgroundColor,
    this.textColor,
  });
}

class ErrorEvent extends UIEvent {
  final Failure failure;
  const ErrorEvent(this.failure);
}

class NavigateTo extends UIEvent {
  final String route;
  final Map<String, dynamic>? arguments;
  final bool offAll;

  const NavigateTo(this.route, {this.arguments, this.offAll = false});
}

class ShowDialogEvent extends UIEvent {
  final Widget dialog;
  const ShowDialogEvent(this.dialog);
}

class PopEvent extends UIEvent {
  const PopEvent();
}

/// Semantic intent event: controller signals that the Assign Subscription
/// dialog should be shown. Carries ONLY data — no Widget, no callback,
/// no BuildContext. The screen is responsible for widget construction,
/// dialog rendering, and forwarding the user's raw input back to the controller.
class OpenAssignSubscriptionDialogEvent extends UIEvent {
  final String companyId;
  final String companyName;
  final List<Plan> plans;
  final List<PluginEntity> plugins;

  const OpenAssignSubscriptionDialogEvent({
    required this.companyId,
    required this.companyName,
    required this.plans,
    required this.plugins,
  });
}

