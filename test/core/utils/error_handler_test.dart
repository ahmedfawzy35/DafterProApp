import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dafter_pro_app/core/utils/error_handler.dart';
import 'package:dafter_pro_app/core/error/failures.dart';
import 'package:dafter_pro_app/core/constants/app_strings.dart';
import 'package:dafter_pro_app/core/localization/app_translations.dart';

void main() {
  // Initialize Get for translations
  setUp(() {
    Get.clearTranslations();
    Get.addTranslations(AppTranslations().keys);
    Get.updateLocale(const Locale('ar', 'SA')); // Match AppTranslations key
  });

  group('ErrorHandler.resolveMessage', () {
    test('should return network error message for NetworkFailure', () {
      const failure = NetworkFailure();
      final result = ErrorHandler.resolveMessage(failure);
      expect(result, AppTranslations().keys['ar_SA']![AppStrings.networkError]);
    });

    test('should return session expired for AuthFailure with sessionExpired reason', () {
      const failure = AuthFailure('test', reason: AuthFailureReason.sessionExpired);
      final result = ErrorHandler.resolveMessage(failure);
      expect(result, AppTranslations().keys['ar_SA']![AppStrings.sessionExpired]);
    });

    test('should return unauthorized for AuthFailure with unauthorized reason', () {
      const failure = AuthFailure('test', reason: AuthFailureReason.unauthorized);
      final result = ErrorHandler.resolveMessage(failure);
      expect(result, AppTranslations().keys['ar_SA']![AppStrings.unauthorized]);
    });

    test('should return safe server error message for ServerFailure', () {
      const failure = ServerFailure('very sensitive backend error message');
      final result = ErrorHandler.resolveMessage(failure);
      expect(result, AppTranslations().keys['ar_SA']![AppStrings.serverError]);
      // Verify it DOES NOT use the raw message
      expect(result, isNot(contains('very sensitive')));
    });

    test('should return unexpected error for unknown failures', () {
      const failure = UnknownFailure('test');
      final result = ErrorHandler.resolveMessage(failure);
      expect(result, AppTranslations().keys['ar_SA']![AppStrings.unexpectedError]);
    });
  });
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
