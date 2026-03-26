import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dafter_pro_app/core/error/failures.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/plan.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/plugin_entity.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/subscription_form_details.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/subscription_status.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/usecases/get_subscription_form_details_usecase.dart';

// ── Manual Stub Repository ─────────────────────────────────────────────────

class _StubRepo implements ISubscriptionsRepository {
  final Either<Failure, List<Plan>> plansResult;
  final Either<Failure, List<PluginEntity>> pluginsResult;

  _StubRepo({required this.plansResult, required this.pluginsResult});

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async => plansResult;

  @override
  Future<Either<Failure, List<PluginEntity>>> getPlugins() async =>
      pluginsResult;

  // Unused in this usecase — no-op stubs:
  @override
  Future<Either<Failure, Plan>> createPlan(Plan plan) => throw UnimplementedError();
  @override
  Future<Either<Failure, PluginEntity>> createPlugin(PluginEntity plugin) => throw UnimplementedError();
  @override
  Future<Either<Failure, SubscriptionStatus>> getCompanySubscriptionStatus(String companyId) => throw UnimplementedError();
  @override
  Future<Either<Failure, Unit>> assignSubscriptionToCompany(String companyId, String planId, List<String> pluginIds) => throw UnimplementedError();
}

// ── Test Data ──────────────────────────────────────────────────────────────

final _plan = Plan(
  id: 'p1',
  name: 'Growth',
  displayName: 'Growth',
  monthlyPrice: 49.99,
  annualPrice: 499.99,
  maxUsers: 20,
  maxBranches: 3,
);

final _plugin = PluginEntity(id: 'pl1', name: 'HR Module', price: 9.99);

final _serverFailure = ServerFailure('Server error');

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  group('GetSubscriptionFormDetailsUseCase', () {
    test('returns Right(SubscriptionFormDetails) when both succeed', () async {
      final useCase = GetSubscriptionFormDetailsUseCase(
        _StubRepo(
          plansResult: Right([_plan]),
          pluginsResult: Right([_plugin]),
        ),
      );

      final result = await useCase();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (details) {
          expect(details, isA<SubscriptionFormDetails>());
          expect(details.plans, hasLength(1));
          expect(details.plugins, hasLength(1));
          expect(details.plans.first.name, 'Growth');
          expect(details.plugins.first.name, 'HR Module');
        },
      );
    });

    test('returns Left(Failure) when plans fetch fails', () async {
      final useCase = GetSubscriptionFormDetailsUseCase(
        _StubRepo(
          plansResult: Left(_serverFailure),
          pluginsResult: Right([_plugin]),
        ),
      );

      final result = await useCase();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure.message, 'Server error'),
        (_) => fail('Expected Left'),
      );
    });

    test('returns Left(Failure) when plugins fetch fails', () async {
      final useCase = GetSubscriptionFormDetailsUseCase(
        _StubRepo(
          plansResult: Right([_plan]),
          pluginsResult: Left(_serverFailure),
        ),
      );

      final result = await useCase();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure.message, 'Server error'),
        (_) => fail('Expected Left'),
      );
    });

    test('returns empty lists when both return empty Right', () async {
      final useCase = GetSubscriptionFormDetailsUseCase(
        _StubRepo(
          plansResult: Right([]),
          pluginsResult: Right([]),
        ),
      );

      final result = await useCase();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (details) {
          expect(details.plans, isEmpty);
          expect(details.plugins, isEmpty);
        },
      );
    });
  });
}
