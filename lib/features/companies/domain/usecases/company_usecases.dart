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

/// Command: Creates a new company.
class CreateCompanyUseCase {
  final ICompanyRepository repository;
  CreateCompanyUseCase(this.repository);

  Future<Either<Failure, Company>> call(Company company) =>
      repository.createCompany(company);
}

/// Command: Updates an existing company.
class UpdateCompanyUseCase {
  final ICompanyRepository repository;
  UpdateCompanyUseCase(this.repository);

  Future<Either<Failure, Unit>> call(Company company) =>
      repository.updateMyCompany(company);
}

/// Command: Deletes a company by ID.
class DeleteCompanyUseCase {
  final ICompanyRepository repository;
  DeleteCompanyUseCase(this.repository);

  Future<Either<Failure, Unit>> call(int id) => repository.deleteCompany(id);
}
