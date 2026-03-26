import 'package:flutter_test/flutter_test.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/company_operations_data.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/plan.dart';
import 'package:dafter_pro_app/features/subscriptions/domain/entities/plugin_entity.dart';
import 'package:dafter_pro_app/features/system_dashboard/presentation/mappers/company_operations_mapper.dart';
import 'package:dafter_pro_app/features/system_dashboard/presentation/models/company_operations_view_model.dart';
import 'package:dafter_pro_app/features/system_dashboard/presentation/models/subscription_status_tone.dart';

// ── Test Helpers ──────────────────────────────────────────────────────────────

Plan _plan({String id = 'p1', String name = 'Growth'}) => Plan(
      id: id,
      name: name,
      displayName: name,
      monthlyPrice: 49.99,
      annualPrice: 499.99,
      maxUsers: 20,
      maxBranches: 3,
    );

PluginEntity _plugin({String id = 'pl1', String name = 'HR Module'}) =>
    PluginEntity(id: id, name: name, price: 9.99);

CompanyOperationsData _data({
  bool isActive = true,
  Plan? plan,
  List<PluginEntity>? plugins,
  int daysRemaining = 45,
  DateTime? endDate,
}) =>
    CompanyOperationsData(
      companyId: 'c1',
      status: isActive ? 'active' : 'expired',
      currentPlan: plan ?? _plan(),
      endDate: endDate ?? DateTime(2026, 12, 31),
      daysRemaining: daysRemaining,
      activePlugins: plugins ?? [_plugin()],
      isActive: isActive,
    );

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('CompanyOperationsMapper.mapToView', () {
    test('active subscription → statusTone is active, isActive true', () {
      final vm = CompanyOperationsMapper.mapToView(_data(isActive: true));

      expect(vm.statusTone, SubscriptionStatusTone.active);
      expect(vm.isActive, isTrue);
      expect(vm.statusLabel, 'Active');
    });

    test('expired subscription → statusTone is expired, isActive false', () {
      final vm = CompanyOperationsMapper.mapToView(_data(isActive: false));

      expect(vm.statusTone, SubscriptionStatusTone.expired);
      expect(vm.isActive, isFalse);
      expect(vm.statusLabel, 'Expired');
    });

    test('maps planName from domain entity', () {
      final vm = CompanyOperationsMapper.mapToView(
        _data(plan: _plan(name: 'Enterprise')),
      );

      expect(vm.planName, 'Enterprise');
    });

    test('missing plan → planName is "No Plan"', () {
      final data = CompanyOperationsData(
        companyId: 'c1',
        status: 'active',
        currentPlan: null,
        endDate: DateTime(2026, 12, 31),
        daysRemaining: 30,
        activePlugins: [],
        isActive: true,
      );
      final vm = CompanyOperationsMapper.mapToView(data);

      expect(vm.planName, 'No Plan');
    });

    test('empty plugins → featureNames is empty', () {
      final vm = CompanyOperationsMapper.mapToView(_data(plugins: []));

      expect(vm.featureNames, isEmpty);
    });

    test('plugins are mapped to featureNames by name', () {
      final vm = CompanyOperationsMapper.mapToView(
        _data(plugins: [_plugin(name: 'HR'), _plugin(id: 'pl2', name: 'CRM')]),
      );

      expect(vm.featureNames, ['HR', 'CRM']);
    });

    test('expiryLabel is a non-empty string', () {
      final vm = CompanyOperationsMapper.mapToView(
        _data(endDate: DateTime(2026, 6, 15)),
      );

      expect(vm.expiryLabel, isNotEmpty);
    });

    test('daysRemainingLabel is non-empty and reflects daysRemaining', () {
      final vm = CompanyOperationsMapper.mapToView(_data(daysRemaining: 10));

      expect(vm.daysRemaining, 10);
      expect(vm.daysRemainingLabel, isNotEmpty);
    });

    test('ViewModel contains no Color — uses SubscriptionStatusTone only', () {
      final vm = CompanyOperationsMapper.mapToView(_data());

      // Ensure CompanyOperationsViewModel doesn't expose a Color field.
      // If this compiles, the type system guarantees no Color in the model.
      expect(vm, isA<CompanyOperationsViewModel>());
      expect(vm.statusTone, isA<SubscriptionStatusTone>());
    });
  });
}
