import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/entities/user.dart';

abstract class IUsersRepository {
  /// جلب مستخدمي شركة محددة بواسطة companyId (للسوبر أدمن والأدمن)
  Future<Either<Failure, List<User>>> getUsersByCompany(String companyId);

  /// جلب مستخدمي الشركة بناءً على المستخدم الحالي (من JWT)
  Future<Either<Failure, List<User>>> getMyCompanyUsers();

  /// جلب الأدوار المتاحة في النظام — GET /api/v1/Roles
  Future<Either<Failure, List<String>>> getAvailableRoles();

  /// جلب الفروع المتاحة في النظام — GET /api/v1/branches
  Future<Either<Failure, List<Map<String, dynamic>>>> getAvailableBranches();

  Future<Either<Failure, User>> getUserDetails(String userId);
  Future<Either<Failure, User>> createUser(User user, String password);
  Future<Either<Failure, Unit>> updateUser(User user);
  Future<Either<Failure, Unit>> deleteUser(String userId);
  Future<Either<Failure, Unit>> updateUserPermissions(String userId, List<String> permissions);
}
