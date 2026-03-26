import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/subscription_form_details.dart';
import '../repositories/subscriptions_repository.dart';

/// Query UseCase: Fetches plans and plugins in parallel.
/// The controller calls this single usecase instead of doing two
/// separate Get.find fetches inside its own method.
class GetSubscriptionFormDetailsUseCase {
  final ISubscriptionsRepository repository;

  GetSubscriptionFormDetailsUseCase(this.repository);

  Future<Either<Failure, SubscriptionFormDetails>> call() async {
    final results = await Future.wait([
      repository.getPlans(),
      repository.getPlugins(),
    ]);

    final plansResult = results[0] as Either<Failure, dynamic>;
    final pluginsResult = results[1] as Either<Failure, dynamic>;

    // If either fetch fails, surface the first failure.
    if (plansResult.isLeft()) return Left(plansResult.fold((l) => l, (_) => throw StateError('')));
    if (pluginsResult.isLeft()) return Left(pluginsResult.fold((l) => l, (_) => throw StateError('')));

    return Right(SubscriptionFormDetails(
      plans: plansResult.fold((_) => [], (r) => r),
      plugins: pluginsResult.fold((_) => [], (r) => r),
    ));
  }
}
