import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/branch.dart';
import '../../domain/repositories/branch_repository.dart';
import '../datasources/branch_remote_datasource.dart';
import '../models/branch_model.dart';

class BranchRepositoryImpl implements IBranchRepository {
  final BranchRemoteDataSource remoteDataSource;

  BranchRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Branch>>> getBranches() async {
    try {
      final models = await remoteDataSource.getBranches();
      return Right(models.map((e) => e.toEntity()).toList());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while fetching branches.'));
    }
  }

  @override
  Future<Either<Failure, Branch>> getBranchById(int id) async {
    try {
      final model = await remoteDataSource.getBranchById(id);
      return Right(model.toEntity());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while fetching the branch.'));
    }
  }

  @override
  Future<Either<Failure, Branch>> createBranch(Branch branch) async {
    try {
      final model = await remoteDataSource.createBranch(BranchModel.fromEntity(branch));
      return Right(model.toEntity());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while creating the branch.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateBranch(Branch branch) async {
    try {
      await remoteDataSource.updateBranch(BranchModel.fromEntity(branch));
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while updating the branch.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteBranch(int id) async {
    try {
      await remoteDataSource.deleteBranch(id);
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while deleting the branch.'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getBranchStatus(int id) async {
    try {
      final status = await remoteDataSource.getBranchStatus(id);
      return Right(status);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred while fetching branch status.'));
    }
  }
}
