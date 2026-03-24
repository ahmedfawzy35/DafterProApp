import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/company.dart';
import '../repositories/companies_repository.dart';

class CreateCompanyUseCase implements UseCase<Company, Company> {
  final ICompanyRepository repository;

  CreateCompanyUseCase(this.repository);

  @override
  Future<Either<Failure, Company>> call(Company params) async {
    return await repository.createCompany(params);
  }
}
