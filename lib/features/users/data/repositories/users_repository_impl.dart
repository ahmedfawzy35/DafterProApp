import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/users_repository.dart';
import '../datasources/users_remote_data_source.dart';
import '../models/user_model.dart';

class UsersRepositoryImpl implements IUsersRepository {
  final UsersRemoteDataSource remoteDataSource;

  UsersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<User>>> getUsersByCompany(int companyId) async {
    try {
      final models = await remoteDataSource.getUsersByCompany(companyId);
      return Right(models.cast<User>());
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
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, User>> getUserDetails(int userId) async {
    try {
      final model = await remoteDataSource.getUserDetails(userId);
      return Right(model);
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
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteUser(int userId) async {
    try {
      await remoteDataSource.deleteUser(userId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateUserPermissions(int userId, List<String> permissions) async {
    try {
      await remoteDataSource.updateUserPermissions(userId, permissions);
      return const Right(unit);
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
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }
}
