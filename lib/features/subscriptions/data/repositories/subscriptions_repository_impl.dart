import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/plugin_entity.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/subscriptions_repository.dart';
import '../datasources/subscriptions_remote_data_source.dart';
import '../models/plan_model.dart';
import '../models/plugin_model.dart';

class SubscriptionsRepositoryImpl implements ISubscriptionsRepository {
  final SubscriptionsRemoteDataSource remoteDataSource;

  SubscriptionsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async {
    try {
      final models = await remoteDataSource.getPlans();
      return Right(models);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Plan>> createPlan(Plan plan) async {
    try {
      final model = PlanModel.fromEntity(plan);
      final createdModel = await remoteDataSource.createPlan(model);
      return Right(createdModel);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, List<PluginEntity>>> getPlugins() async {
    try {
      final models = await remoteDataSource.getPlugins();
      return Right(models);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, PluginEntity>> createPlugin(PluginEntity plugin) async {
    try {
      final model = PluginModel.fromEntity(plugin);
      final createdModel = await remoteDataSource.createPlugin(model);
      return Right(createdModel);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, SubscriptionStatus>> getCompanySubscriptionStatus(String companyId) async {
    try {
      final model = await remoteDataSource.getCompanySubscriptionStatus(companyId);
      return Right(model);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> assignSubscriptionToCompany(String companyId, String planId, List<String> pluginIds) async {
    try {
      await remoteDataSource.assignSubscriptionToCompany(companyId, planId, pluginIds);
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }
}
