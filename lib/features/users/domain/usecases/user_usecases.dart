import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/users_repository.dart';

class GetCompanyUsersUseCase {
  final IUsersRepository repository;
  GetCompanyUsersUseCase(this.repository);

  /// جلب مستخدمي شركة بالاي دي (للسوبر أدمن)
  Future<Either<Failure, List<User>>> call(int companyId) {
    return repository.getUsersByCompany(companyId);
  }
}

class GetMyCompanyUsersUseCase {
  final IUsersRepository repository;
  GetMyCompanyUsersUseCase(this.repository);

  /// جلب مستخدمي الشركة بالمستخدم الحالي (معلومات من JWT)
  Future<Either<Failure, List<User>>> call() {
    return repository.getMyCompanyUsers();
  }
}

class GetUserDetailsUseCase {
  final IUsersRepository repository;
  GetUserDetailsUseCase(this.repository);

  Future<Either<Failure, User>> call(int userId) {
    return repository.getUserDetails(userId);
  }
}

class CreateUserUseCase {
  final IUsersRepository repository;
  CreateUserUseCase(this.repository);

  Future<Either<Failure, User>> call(User user, String password) {
    return repository.createUser(user, password);
  }
}

class UpdateUserUseCase {
  final IUsersRepository repository;
  UpdateUserUseCase(this.repository);

  Future<Either<Failure, Unit>> call(User user) {
    return repository.updateUser(user);
  }
}

class DeleteUserUseCase {
  final IUsersRepository repository;
  DeleteUserUseCase(this.repository);

  Future<Either<Failure, Unit>> call(int userId) {
    return repository.deleteUser(userId);
  }
}

class UpdateUserPermissionsUseCase {
  final IUsersRepository repository;
  UpdateUserPermissionsUseCase(this.repository);

  Future<Either<Failure, Unit>> call(int userId, List<String> permissions) {
    return repository.updateUserPermissions(userId, permissions);
  }
}

class GetAvailableRolesUseCase {
  final IUsersRepository repository;
  GetAvailableRolesUseCase(this.repository);

  /// يجلب الأدوار المتاحة من: GET /api/v1/Roles
  Future<Either<Failure, List<String>>> call() {
    return repository.getAvailableRoles();
  }
}
