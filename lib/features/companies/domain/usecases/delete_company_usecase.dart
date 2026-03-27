import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/companies_repository.dart';

/// Command: Deletes a company by ID.
class DeleteCompanyUseCase implements UseCase<Unit, int> {
  final ICompanyRepository repository;
  DeleteCompanyUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(int id) => repository.deleteCompany(id);
}
