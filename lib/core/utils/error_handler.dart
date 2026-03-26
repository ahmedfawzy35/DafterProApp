import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../error/failures.dart';
import '../constants/app_strings.dart';
import '../services/logger_service.dart';

/// A centralized handler to map domain Failures to user-friendly messages
/// and uniform UI display, ensuring no raw exception details leak safely.
class ErrorHandler {
  static ILoggerService? _logger;

  /// Explicit initialization of the logging side-effect.
  static void init(ILoggerService logger) {
    _logger = logger;
  }

  /// Defines pure mapping of Failures to strings. Highly testable.
  static String resolveMessage(Failure failure) {
    if (failure is NetworkFailure) {
      return AppStrings.networkError.tr;
    } else if (failure is AuthFailure) {
      if (failure.reason == AuthFailureReason.unauthorized) {
        return AppStrings.unauthorized.tr; // "You don't have permission..."
      }
      return AppStrings.sessionExpired.tr; // "Session expired..."
    } else if (failure is CacheFailure) {
      return AppStrings.cacheError.tr;
    } else if (failure is ServerFailure) {
      // Default to safe generic backend message.
      // We explicitly ignore `failure.message` to avoid leaking backend strings.
      // If a specific backend message needs to be shown, it should be mapped
      // to a specialized safe Failure subclass in the Repository domain layer.
      return AppStrings.serverError.tr; // "Server error. Please try again later."
    }

    return AppStrings.unexpectedError.tr;
  }

  /// Evaluates and shows a failure notification using Get.snackbar.
  static void show(Failure failure) {
    // Log the raw failure before resolution for developer observability
    _logger?.error(
      'UI Error Encountered: ${failure.runtimeType}',
      error: failure,
      tag: 'ErrorHandler',
    );

    final message = resolveMessage(failure);

    Color bgColor = Colors.redAccent;
    if (failure is NetworkFailure) {
      bgColor = Colors.orangeAccent;
    }

    // Do not show snackbar again if it is already open to avoid spamming same message repeatedly.
    if (Get.isSnackbarOpen) {
      // Logic to prevent duplicate snackbars can be added here if needed.
    }

    Get.snackbar(
      AppStrings.error.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: bgColor,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      isDismissible: true,
      duration: const Duration(seconds: 4),
    );
  }
}
