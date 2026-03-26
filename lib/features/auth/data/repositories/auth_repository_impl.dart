import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../../../core/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, AuthTokens>> login({required String email, required String password}) async {
    try {
      final tokenModel = await remoteDataSource.login(email, password);
      await localDataSource.saveTokens(tokenModel.accessToken, tokenModel.refreshToken);
      return Right(tokenModel.toEntity());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final userModel = await remoteDataSource.getCurrentUser();
      return Right(userModel.toEntity());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearSession();
      return const Right(null);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on UnauthorizedException catch (e) {
      await localDataSource.clearSession(); // Clear anyway
      return Left(AuthFailure(e.message, reason: e.code == '403' ? AuthFailureReason.unauthorized : AuthFailureReason.sessionExpired));
    } on ServerException catch (e) {
      await localDataSource.clearSession(); // Clear anyway
      return Left(ServerFailure(e.message));
    } catch (e) {
      await localDataSource.clearSession();
      return const Left(ServerFailure('Unexpected error occurred'));
    }
  }
}
