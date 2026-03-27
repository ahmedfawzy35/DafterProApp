import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/company.dart';
import '../repositories/companies_repository.dart';

/// Command: Updates an existing company.
class UpdateCompanyUseCase implements UseCase<Unit, Company> {
  final ICompanyRepository repository;

  UpdateCompanyUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(Company params) async {
    return await repository.updateMyCompany(params);
  }
}
