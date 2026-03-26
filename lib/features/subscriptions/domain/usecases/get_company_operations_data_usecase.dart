import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/company_operations_data.dart';
import '../repositories/subscriptions_repository.dart';

/// Query UseCase: Fetches raw subscription status and maps it to
/// the [CompanyOperationsData] domain model.
/// Returns ZERO UI-specific strings — that's the Mapper's job.
class GetCompanyOperationsDataUseCase {
  final ISubscriptionsRepository repository;

  GetCompanyOperationsDataUseCase(this.repository);

  Future<Either<Failure, CompanyOperationsData>> call(String companyId) async {
    final result = await repository.getCompanySubscriptionStatus(companyId);
    return result.map(CompanyOperationsData.fromStatus);
  }
}
