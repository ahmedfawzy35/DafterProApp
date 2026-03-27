import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/branch.dart';
import '../repositories/branch_repository.dart';

class CreateBranchUseCase implements UseCase<Branch, Branch> {
  final IBranchRepository repository;

  CreateBranchUseCase(this.repository);

  @override
  Future<Either<Failure, Branch>> call(Branch params) async {
    return await repository.createBranch(params);
  }
}
