import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dafter_pro_app/core/base/ui_event.dart';
import 'package:dafter_pro_app/core/base/view_state.dart';
import 'package:dafter_pro_app/core/error/failures.dart';
import 'package:dafter_pro_app/features/companies/domain/entities/company.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/plan.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/plugin_entity.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/subscription_status.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/usecases/get_company_operations_data_usecase.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/usecases/get_subscription_form_details_usecase.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/usecases/subscription_usecases.dart';
import 'package:dafter_pro_app/features/system_dashboard/presentation/controllers/company_operations_controller.dart';
import 'package:dafter_pro_app/features/system_dashboard/presentation/models/company_operations_view_model.dart';


// ── Manual Stub Repository ─────────────────────────────────────────────────

class _StubSuccessRepo implements ISubscriptionsRepository {
  final Plan plan;
  final List<PluginEntity> plugins;

  _StubSuccessRepo({required this.plan, required this.plugins});

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async => Right([plan]);

  @override
  Future<Either<Failure, List<PluginEntity>>> getPlugins() async =>
      Right(plugins);

  @override
  Future<Either<Failure, SubscriptionStatus>> getCompanySubscriptionStatus(
      String companyId) async =>
      Right(SubscriptionStatus(
        companyId: companyId,
        status: 'active',
        currentPlan: plan,
        endDate: '2026-12-31',
        daysRemaining: 270,
        activePlugins: plugins,
      ));

  @override
  Future<Either<Failure, Unit>> assignSubscriptionToCompany(
          String companyId, String planId, List<String> pluginIds) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Plan>> createPlan(Plan plan) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, PluginEntity>> createPlugin(PluginEntity plugin) =>
      throw UnimplementedError();
}

class _StubFailureRepo implements ISubscriptionsRepository {
  final Failure failure;
  _StubFailureRepo(this.failure);

  @override
  Future<Either<Failure, SubscriptionStatus>> getCompanySubscriptionStatus(
          String _) async =>
      Left(failure);

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async => Left(failure);

  @override
  Future<Either<Failure, List<PluginEntity>>> getPlugins() async =>
      Left(failure);

  @override
  Future<Either<Failure, Unit>> assignSubscriptionToCompany(
          String a, String b, List<String> c) async =>
      Left(failure);

  @override
  Future<Either<Failure, Plan>> createPlan(Plan plan) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, PluginEntity>> createPlugin(PluginEntity plugin) =>
      throw UnimplementedError();
}

class _EmptyPlansRepo extends _StubSuccessRepo {
  _EmptyPlansRepo({required super.plan, required super.plugins});

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async => const Right([]);
}

// ── Test Helpers ──────────────────────────────────────────────────────────────

final _plan = Plan(
  id: 'p1',
  name: 'Growth',
  displayName: 'Growth',
  monthlyPrice: 49.99,
  annualPrice: 499.99,
  maxUsers: 10,
  maxBranches: 2,
);

final _plugin = PluginEntity(id: 'pl1', name: 'HR', price: 9.99);

final _company = Company(
  id: 1,
  name: 'Acme Corp',
  taxId: '12345',
  businessType: 'IT',
  hasBranches: false,
  manageInventory: false,
);

CompanyOperationsController _makeController(ISubscriptionsRepository repo) {
  return CompanyOperationsController(
    getOperationsData: GetCompanyOperationsDataUseCase(repo),
    getFormDetails: GetSubscriptionFormDetailsUseCase(repo),
    assignSubscription: AssignSubscriptionUseCase(repo),
  );
}

// ── Collect events helper ──────────────────────────────────────────────────

Future<List<UIEvent>> _collectEvents(
  CompanyOperationsController ctrl,
  Future<void> Function() action,
) async {
  final events = <UIEvent>[];
  final sub = ctrl.events.listen(events.add);
  await action();
  await Future<void>.delayed(Duration.zero);
  await sub.cancel();
  return events;
}

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('CompanyOperationsController.fetchCompanyDetails', () {
    test('success → state becomes Success<CompanyOperationsViewModel>', () async {
      final ctrl = _makeController(
          _StubSuccessRepo(plan: _plan, plugins: [_plugin]));
      ctrl.company.value = _company;

      await ctrl.fetchCompanyDetails();

      expect(ctrl.state.value, isA<Success<CompanyOperationsViewModel>>());
      final vm =
          (ctrl.state.value as Success<CompanyOperationsViewModel>).data;
      expect(vm.planName, 'Growth');
      ctrl.onClose();
    });

    test('failure → state becomes Error and ErrorEvent is emitted', () async {
      final failure = ServerFailure('Network error');
      final ctrl = _makeController(_StubFailureRepo(failure));
      ctrl.company.value = _company;

      final events = await _collectEvents(ctrl, ctrl.fetchCompanyDetails);

      expect(ctrl.state.value, isA<Error<CompanyOperationsViewModel>>());
      expect(events, hasLength(1));
      expect(events.first, isA<ErrorEvent>());
      expect((events.first as ErrorEvent).failure, failure);
      ctrl.onClose();
    });
  });

  group('CompanyOperationsController.showAssignSubscriptionDialog', () {
    test(
        'with plans available → emits OpenAssignSubscriptionDialogEvent (NOT ShowDialogEvent)',
        () async {
      final ctrl = _makeController(
          _StubSuccessRepo(plan: _plan, plugins: [_plugin]));
      ctrl.company.value = _company;

      final events =
          await _collectEvents(ctrl, ctrl.showAssignSubscriptionDialog);

      expect(events, hasLength(1));
      // CRITICAL: must be semantic data-only event, NOT ShowDialogEvent carrying a Widget
      expect(events.first, isA<OpenAssignSubscriptionDialogEvent>());
      expect(events.first, isNot(isA<ShowDialogEvent>()));

      final dialogEvent = events.first as OpenAssignSubscriptionDialogEvent;
      expect(dialogEvent.plans, hasLength(1));
      expect(dialogEvent.plans.first.name, 'Growth');
      expect(dialogEvent.plugins, hasLength(1));
      expect(dialogEvent.companyName, 'Acme Corp');
      // Confirm no callback in event — data-only payload
      expect(dialogEvent.companyId, '1');
      ctrl.onClose();
    });

    test('with empty plans → emits ShowSnackbar error, no dialog event',
        () async {
      final ctrl = _makeController(
          _EmptyPlansRepo(plan: _plan, plugins: [_plugin]));
      ctrl.company.value = _company;

      final events =
          await _collectEvents(ctrl, ctrl.showAssignSubscriptionDialog);

      expect(events, hasLength(1));
      expect(events.first, isA<ShowSnackbar>());
      expect(events, isNot(anyElement(isA<OpenAssignSubscriptionDialogEvent>())));
      ctrl.onClose();
    });

    test('on fetch failure → emits ErrorEvent with failure', () async {
      final failure = ServerFailure('Plans unavailable');
      final ctrl = _makeController(_StubFailureRepo(failure));
      ctrl.company.value = _company;

      final events =
          await _collectEvents(ctrl, ctrl.showAssignSubscriptionDialog);

      expect(events, hasLength(1));
      expect(events.first, isA<ErrorEvent>());
      expect((events.first as ErrorEvent).failure, failure);
      ctrl.onClose();
    });
  });

  group('CompanyOperationsController.assignSubscription', () {
    test('success → emits success ShowSnackbar', () async {
      final ctrl = _makeController(
          _StubSuccessRepo(plan: _plan, plugins: [_plugin]));
      ctrl.company.value = _company;

      final events = await _collectEvents(
        ctrl,
        () async => ctrl.assignSubscription('p1', ['pl1']),
      );

      final snackbars = events.whereType<ShowSnackbar>().toList();
      expect(snackbars, isNotEmpty);
      expect(snackbars.first.title, 'Success');
      ctrl.onClose();
    });

    test('failure → emits ErrorEvent', () async {
      final failure = ServerFailure('Assignment failed');
      final ctrl = _makeController(_StubFailureRepo(failure));
      ctrl.company.value = _company;

      final events = await _collectEvents(
        ctrl,
        () async => ctrl.assignSubscription('p1', []),
      );

      expect(events, hasLength(1));
      expect(events.first, isA<ErrorEvent>());
      expect((events.first as ErrorEvent).failure, failure);
      ctrl.onClose();
    });
  });
}
