import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/entities/user.dart';
import '../../domain/repositories/users_repository.dart';
import '../datasources/users_remote_data_source.dart';
import '../../../../core/models/user_model.dart';

class UsersRepositoryImpl implements IUsersRepository {
  final UsersRemoteDataSource remoteDataSource;

  UsersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<User>>> getUsersByCompany(String companyId) async {
    try {
      final parsedId = int.tryParse(companyId) ?? 0;
      final models = await remoteDataSource.getUsersByCompany(parsedId);
      return Right(models.cast<User>());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, List<User>>> getMyCompanyUsers() async {
    try {
      final models = await remoteDataSource.getMyCompanyUsers();
      return Right(models.cast<User>());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, User>> getUserDetails(String userId) async {
    try {
      final parsedId = int.tryParse(userId) ?? 0;
      final model = await remoteDataSource.getUserDetails(parsedId);
      return Right(model);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, User>> createUser(User user, String password) async {
    try {
      final model = UserModel.fromEntity(user);
      final createdModel = await remoteDataSource.createUser(model, password);
      return Right(createdModel);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateUser(User user) async {
    try {
      final model = UserModel.fromEntity(user);
      await remoteDataSource.updateUser(model);
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteUser(String userId) async {
    try {
      final parsedId = int.tryParse(userId) ?? 0;
      await remoteDataSource.deleteUser(parsedId);
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateUserPermissions(String userId, List<String> permissions) async {
    try {
      final parsedId = int.tryParse(userId) ?? 0;
      await remoteDataSource.updateUserPermissions(parsedId, permissions);
      return const Right(unit);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getAvailableRoles() async {
    try {
      final roles = await remoteDataSource.getAvailableRoles();
      return Right(roles);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getAvailableBranches() async {
    try {
      final branches = await remoteDataSource.getAvailableBranches();
      return Right(branches);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }
}
