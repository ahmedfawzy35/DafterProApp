import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/entities/user.dart';
import '../entities/auth_tokens.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthTokens>> login({required String email, required String password});
  Future<Either<Failure, User>> getCurrentUser();
  Future<Either<Failure, void>> logout();
}
