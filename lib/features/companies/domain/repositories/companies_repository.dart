import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/company.dart';

abstract class ICompanyRepository {
  Future<Either<Failure, Company>> getMyCompany();
  Future<Either<Failure, Company>> createCompany(Company company);
  Future<Either<Failure, Unit>> updateMyCompany(Company company);
  Future<Either<Failure, List<Company>>> getAllCompanies({int page = 1, int size = 20, String search = ''});
  Future<Either<Failure, Unit>> deleteCompany(int id);
}
