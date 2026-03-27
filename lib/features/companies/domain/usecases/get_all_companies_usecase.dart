import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/company.dart';
import '../repositories/companies_repository.dart';

/// Query: Fetches all companies (with optional search).
class GetAllCompaniesUseCase {
  final ICompanyRepository repository;
  GetAllCompaniesUseCase(this.repository);

  Future<Either<Failure, List<Company>>> call({
    int page = 1,
    int size = 20,
    String search = '',
  }) =>
      repository.getAllCompanies(page: page, size: size, search: search);
}
