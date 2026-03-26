import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/company.dart';
import '../../domain/repositories/companies_repository.dart';
import '../datasources/companies_remote_data_source.dart';
import '../models/company_model.dart';

class CompanyRepositoryImpl implements ICompanyRepository {
  final CompanyRemoteDataSource remoteDataSource;

  CompanyRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Company>> getMyCompany() async {
    try {
      final model = await remoteDataSource.getMyCompany();
      return Right(model.toEntity());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while fetching company.'));
    }
  }

  @override
  Future<Either<Failure, Company>> createCompany(Company company) async {
    try {
      final model = await remoteDataSource.createCompany(CompanyModel.fromEntity(company));
      return Right(model.toEntity());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while creating company.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateMyCompany(Company company) async {
    try {
      await remoteDataSource.updateMyCompany(CompanyModel.fromEntity(company));
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while updating company.'));
    }
  }

  @override
  Future<Either<Failure, List<Company>>> getAllCompanies({int page = 1, int size = 20, String search = ''}) async {
    try {
      final models = await remoteDataSource.getAllCompanies(page: page, size: size, search: search);
      return Right(models.map((e) => e.toEntity()).toList());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while fetching companies.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCompany(int id) async {
    try {
      await remoteDataSource.deleteCompany(id);
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while deleting company.'));
    }
  }
}
