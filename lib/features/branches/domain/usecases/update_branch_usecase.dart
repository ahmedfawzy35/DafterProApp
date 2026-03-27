import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/branch.dart';
import '../repositories/branch_repository.dart';

class UpdateBranchUseCase implements UseCase<Unit, Branch> {
  final IBranchRepository repository;

  UpdateBranchUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(Branch params) async {
    return await repository.updateBranch(params);
  }
}
