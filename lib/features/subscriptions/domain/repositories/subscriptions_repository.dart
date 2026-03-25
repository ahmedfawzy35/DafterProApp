import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/plan.dart';
import '../entities/plugin_entity.dart';
import '../entities/subscription_status.dart';

abstract class ISubscriptionsRepository {
  Future<Either<Failure, List<Plan>>> getPlans();
  Future<Either<Failure, Plan>> createPlan(Plan plan);
  Future<Either<Failure, List<PluginEntity>>> getPlugins();
  Future<Either<Failure, PluginEntity>> createPlugin(PluginEntity plugin);
  
  Future<Either<Failure, SubscriptionStatus>> getCompanySubscriptionStatus(String companyId);
  Future<Either<Failure, Unit>> assignSubscriptionToCompany(String companyId, String planId, List<String> pluginIds);
}
