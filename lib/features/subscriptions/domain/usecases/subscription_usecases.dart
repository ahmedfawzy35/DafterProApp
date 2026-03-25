import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/plan.dart';
import '../entities/plugin_entity.dart';
import '../entities/subscription_status.dart';
import '../repositories/subscriptions_repository.dart';

class GetPlansUseCase {
  final ISubscriptionsRepository repository;
  GetPlansUseCase(this.repository);
  Future<Either<Failure, List<Plan>>> call() => repository.getPlans();
}

class CreatePlanUseCase {
  final ISubscriptionsRepository repository;
  CreatePlanUseCase(this.repository);
  Future<Either<Failure, Plan>> call(Plan plan) => repository.createPlan(plan);
}

class GetPluginsUseCase {
  final ISubscriptionsRepository repository;
  GetPluginsUseCase(this.repository);
  Future<Either<Failure, List<PluginEntity>>> call() => repository.getPlugins();
}

class CreatePluginUseCase {
  final ISubscriptionsRepository repository;
  CreatePluginUseCase(this.repository);
  Future<Either<Failure, PluginEntity>> call(PluginEntity plugin) => repository.createPlugin(plugin);
}

class GetCompanySubscriptionStatusUseCase {
  final ISubscriptionsRepository repository;
  GetCompanySubscriptionStatusUseCase(this.repository);
  Future<Either<Failure, SubscriptionStatus>> call(String companyId) => repository.getCompanySubscriptionStatus(companyId);
}

class AssignSubscriptionUseCase {
  final ISubscriptionsRepository repository;
  AssignSubscriptionUseCase(this.repository);
  Future<Either<Failure, Unit>> call(String companyId, String planId, List<String> pluginIds) {
    return repository.assignSubscriptionToCompany(companyId, planId, pluginIds);
  }
}
