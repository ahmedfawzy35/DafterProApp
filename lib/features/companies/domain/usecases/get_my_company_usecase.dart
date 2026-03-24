import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/company.dart';
import '../repositories/companies_repository.dart';

class GetMyCompanyUseCase implements UseCase<Company, NoParams> {
  final ICompanyRepository repository;

  GetMyCompanyUseCase(this.repository);

  @override
  Future<Either<Failure, Company>> call(NoParams params) async {
    return await repository.getMyCompany();
  }
}
